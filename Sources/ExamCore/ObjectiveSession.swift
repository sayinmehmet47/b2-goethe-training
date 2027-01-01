import Foundation

public enum SessionStatus: String, Codable, Sendable {
    case active, submitted, expired
}

/// Versioned persistence payload. Restore only through ObjectiveSession's validating initializer.
public struct SessionSnapshot: Codable, Sendable {
    public var version: Int
    public var examID: String
    public var examRevision: Int
    public var module: ExamModule
    public var startedAt: Date
    public var deadline: Date
    public var lastObservedAt: Date
    public var submittedAt: Date?
    public var answers: [String: String]
    /// A play is consumed when playback begins, not when it finishes.
    public var plays: [String: Int]
}

/// Portable strict exam state. The caller injects wall-clock Date values, persists snapshots,
/// and owns display/audio effects. This policy is not tamper-resistant on a user's device.
public struct ObjectiveSession: Sendable {
    public let exam: ObjectiveExam
    public private(set) var snapshot: SessionSnapshot

    public init(exam: ObjectiveExam, now: Date) throws {
        try exam.validate()
        guard now.timeIntervalSinceReferenceDate.isFinite else { throw CoreError.invalidSnapshot }
        self.exam = exam
        snapshot = SessionSnapshot(version: 1, examID: exam.id, examRevision: exam.revision, module: exam.module,
            startedAt: now, deadline: now.addingTimeInterval(Double(exam.module.durationMinutes * 60)),
            lastObservedAt: now, submittedAt: nil, answers: [:], plays: [:])
    }

    public init(exam: ObjectiveExam, snapshot: SessionSnapshot, now: Date) throws {
        try exam.validate()
        guard snapshot.version == 1, snapshot.examID == exam.id,
              snapshot.examRevision == exam.revision, snapshot.module == exam.module,
              [snapshot.startedAt, snapshot.deadline, snapshot.lastObservedAt, now].allSatisfy({ $0.timeIntervalSinceReferenceDate.isFinite }),
              snapshot.deadline == snapshot.startedAt.addingTimeInterval(Double(exam.module.durationMinutes * 60)),
              snapshot.lastObservedAt >= snapshot.startedAt else { throw CoreError.invalidSnapshot }
        if let submitted = snapshot.submittedAt {
            guard submitted >= snapshot.startedAt, submitted < snapshot.deadline,
                  submitted <= snapshot.lastObservedAt else { throw CoreError.invalidSnapshot }
        }
        for (itemID, optionID) in snapshot.answers {
            guard let (_, item) = exam.item(itemID), item.optionIDs.contains(optionID) else {
                throw CoreError.invalidSnapshot
            }
        }
        for part in exam.parts where exam.singleUse(part: part.number) {
            let selected = part.items.compactMap { snapshot.answers[$0.id] }
            guard selected.count == Set(selected).count else { throw CoreError.invalidSnapshot }
        }
        for (passageID, count) in snapshot.plays {
            guard let cap = exam.playbackCap(passageID), (1...cap).contains(count) else {
                throw CoreError.invalidSnapshot
            }
        }
        self.exam = exam
        self.snapshot = snapshot
        _ = status(at: now)
    }

    /// Persists the highest observed time across ordinary restore/clock rollback.
    /// Call on timer ticks and persist before suspension; no extra time after observed expiry.
    public mutating func status(at now: Date) -> SessionStatus {
        if now.timeIntervalSinceReferenceDate.isFinite {
            snapshot.lastObservedAt = max(now, snapshot.lastObservedAt)
        }
        if snapshot.submittedAt != nil { return .submitted }
        return snapshot.lastObservedAt >= snapshot.deadline ? .expired : .active
    }

    public mutating func answer(itemID: String, optionID: String?, at now: Date) throws {
        try requireActive(at: now)
        guard let (part, item) = exam.item(itemID) else { throw CoreError.invalidAnswer }
        if let optionID {
            guard item.optionIDs.contains(optionID) else { throw CoreError.invalidAnswer }
            if exam.singleUse(part: part.number),
               part.items.contains(where: { $0.id != itemID && snapshot.answers[$0.id] == optionID }) {
                throw CoreError.optionAlreadyUsed
            }
        }
        snapshot.answers[itemID] = optionID
    }

    public mutating func beginPlayback(passageID: String, at now: Date) throws {
        try requireActive(at: now)
        guard let cap = exam.playbackCap(passageID) else { throw CoreError.invalidAnswer }
        let used = snapshot.plays[passageID, default: 0]
        guard used < cap else { throw CoreError.playbackLimitReached }
        snapshot.plays[passageID] = used + 1
        // Persist this snapshot before starting audio; interruption never refunds the play.
    }

    public mutating func submit(at now: Date) throws {
        try requireActive(at: now)
        snapshot.submittedAt = snapshot.lastObservedAt
    }

    public mutating func result(at now: Date) -> ObjectiveScore? {
        guard status(at: now) != .active else { return nil }
        let correct = exam.parts.flatMap(\.items).filter {
            snapshot.answers[$0.id] == $0.correctOptionID
        }.count
        // Validated modules always have 30 items.
        return try? ObjectiveScore(correct: correct)
    }

    private mutating func requireActive(at now: Date) throws {
        guard now.timeIntervalSinceReferenceDate.isFinite else { throw CoreError.invalidSnapshot }
        guard status(at: now) == .active else { throw CoreError.sessionEnded }
    }
}

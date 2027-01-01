import ExamCore
import Foundation
import Testing

private let start = Date(timeIntervalSince1970: 10_000)

// Synthetic placeholders only. This fixture establishes structure, not language quality.
private func fixture(_ module: ExamModule) -> ObjectiveExam {
    let counts = module == .lesen ? [9, 6, 6, 6, 3] : [10, 6, 6, 8]
    let parts = counts.enumerated().map { index, count -> ObjectivePart in
        let n = index + 1
        let prefix = "\(module.rawValue)-\(n)"
        let shared = module == .lesen ? n != 3 : n == 3
        let optionCount = module == .lesen ? [4, 8, 3, 7, 7][index] : 3
        let passageCount = module == .hoeren && n == 1 ? 5 : 1
        let passages = (0..<passageCount).map {
            ExamPassage(id: "\(prefix)-p\($0)", germanText: "Nur Testmaterial.", audioSeconds: module == .hoeren ? 42 : nil)
        }
        var options: [ExamOption] = []
        func makeOptions(_ id: String, _ count: Int) -> [String] {
            let values = (0..<count).map { ExamOption(id: "\(id)-o\($0)", germanText: "Testoption \($0)") }
            options += values
            return values.map(\.id)
        }
        let pool = shared ? makeOptions(prefix, optionCount) : []
        let items = (0..<count).map { i -> ObjectiveItem in
            let id = "\(prefix)-q\(i)"
            let ids = shared ? pool : makeOptions(id, module == .hoeren && n == 1 && i % 2 == 0 ? 2 : 3)
            let chosen = module == .lesen && [2, 4, 5].contains(n) ? ids[i] : ids[0]
            let passage = passages[passageCount == 5 ? i / 2 : 0]
            return ObjectiveItem(id: id, germanPrompt: "Testfrage", optionIDs: ids, correctOptionID: chosen,
                passageID: passage.id, evidence: Evidence(quote: "Nur Testmaterial.", audioSecond: module == .hoeren ? Double(i) : nil),
                explanation: ["de": "Test", "en": "Test"],
                distractorReasons: Dictionary(uniqueKeysWithValues: ids.filter { $0 != chosen }.map { ($0, "Test") }))
        }
        return ObjectivePart(number: n, passages: passages, options: options, items: items)
    }
    return ObjectiveExam(id: "synthetic-\(module.rawValue)", revision: 1, module: module,
        source: ContentProvenance(reference: "https://bfu.goethe.de/b2_mod_2MX6/", edition: "2025", rights: "Original test fixture",
            descriptor: "B2 synthetic", review: .pending), parts: parts)
}

@Test func officialScoreTableAndThreshold() throws {
    for (raw, expected) in [(0, 0), (17, 57), (18, 60), (19, 63), (30, 100)] {
        let score = try ObjectiveScore(correct: raw)
        #expect(score.points == expected)
        #expect(score.passed == (raw >= 18))
    }
    #expect(throws: CoreError.invalidScore) { try ObjectiveScore(correct: -1) }
    #expect(throws: CoreError.invalidScore) { try ObjectiveScore(correct: 31) }
}

@Test func validateFullModulesAndRejectCorruption() throws {
    for module in [ExamModule.lesen, .hoeren] {
        try fixture(module).validate()
    }
    var reading = fixture(.lesen)
    reading.parts[1].items[1].correctOptionID = reading.parts[1].items[0].correctOptionID
    // Reuse is forbidden in this matching pool, not in Lesen Teil 1.
    #expect(throws: CoreError.self) { try reading.validate() }
    reading = fixture(.lesen)
    reading.parts[0].items.removeLast()
    #expect(throws: CoreError.self) { try reading.validate() }
    reading = fixture(.lesen)
    reading.parts[0].items[0].evidence.quote = "Missing evidence"
    #expect(throws: CoreError.self) { try reading.validate() }
    reading = fixture(.lesen)
    reading.parts[0].items[0].optionIDs.append("missing")
    #expect(throws: CoreError.self) { try reading.validate() }
    reading = fixture(.lesen)
    reading.parts[0].options.append(reading.parts[0].options[0])
    #expect(throws: CoreError.self) { try reading.validate() }
}

@Test func answerReuseAndLocaleDoNotChangeScoring() throws {
    let exam = fixture(.lesen)
    var session = try ObjectiveSession(exam: exam, now: start)
    let first = exam.parts[0].items[0], second = exam.parts[0].items[1]
    try session.answer(itemID: first.id, optionID: first.correctOptionID, at: start)
    try session.answer(itemID: second.id, optionID: second.correctOptionID, at: start)
    let gap = exam.parts[1].items[0], nextGap = exam.parts[1].items[1]
    try session.answer(itemID: gap.id, optionID: gap.correctOptionID, at: start)
    #expect(throws: CoreError.optionAlreadyUsed) {
        try session.answer(itemID: nextGap.id, optionID: gap.correctOptionID, at: start)
    }
    try session.answer(itemID: nextGap.id, optionID: nextGap.correctOptionID, at: start)
    #expect(first.localizedExplanation(locale: "tr") == first.explanation["de"])
    #expect(session.result(at: start) == nil)
    try session.submit(at: start)
    #expect(session.result(at: start)?.correct == 4)
    #expect(throws: CoreError.sessionEnded) { try session.answer(itemID: first.id, optionID: nil, at: start) }
}

@Test func exactDeadlineAndRestorePreserveLastAnswer() throws {
    let exam = fixture(.lesen)
    var session = try ObjectiveSession(exam: exam, now: start)
    let item = exam.parts[0].items[0], deadline = start.addingTimeInterval(65 * 60)
    try session.answer(itemID: item.id, optionID: item.correctOptionID, at: deadline.addingTimeInterval(-1))
    let data = try JSONEncoder().encode(session.snapshot)
    var restored = try ObjectiveSession(exam: exam, snapshot: JSONDecoder().decode(SessionSnapshot.self, from: data), now: deadline)
    #expect(restored.status(at: deadline) == .expired)
    #expect(restored.result(at: deadline)?.correct == 1)
    #expect(throws: CoreError.sessionEnded) {
        try restored.answer(itemID: item.id, optionID: nil, at: deadline)
    }
    #expect(restored.snapshot.answers[item.id] == item.correctOptionID)
    #expect(restored.status(at: start) == .expired)
}

@Test func passageLedgerSurvivesRestoreAndEnforcesEachCap() throws {
    let exam = fixture(.hoeren)
    var session = try ObjectiveSession(exam: exam, now: start)
    let first = exam.parts[0].items[0], second = exam.parts[0].items[1], third = exam.parts[0].items[2]
    #expect(first.passageID == second.passageID)
    try session.beginPlayback(passageID: first.passageID, at: start)
    let data = try JSONEncoder().encode(session.snapshot)
    session = try ObjectiveSession(exam: exam, snapshot: JSONDecoder().decode(SessionSnapshot.self, from: data), now: start)
    #expect(throws: CoreError.playbackLimitReached) { try session.beginPlayback(passageID: second.passageID, at: start) }
    try session.beginPlayback(passageID: third.passageID, at: start)
    for (index, cap) in [(1, 2), (2, 1), (3, 2)] {
        let passageID = exam.parts[index].passages[0].id
        for _ in 0..<cap { try session.beginPlayback(passageID: passageID, at: start) }
        #expect(throws: CoreError.playbackLimitReached) { try session.beginPlayback(passageID: passageID, at: start) }
    }
}

@Test func rejectUnknownAnswerAndInconsistentSnapshot() throws {
    let exam = fixture(.lesen)
    var session = try ObjectiveSession(exam: exam, now: start)
    let item = exam.parts[0].items[0]
    #expect(throws: CoreError.invalidAnswer) { try session.answer(itemID: item.id, optionID: "unknown", at: start) }
    var snapshot = session.snapshot
    snapshot.answers["unknown"] = item.correctOptionID
    #expect(throws: CoreError.invalidSnapshot) { try ObjectiveSession(exam: exam, snapshot: snapshot, now: start) }
}

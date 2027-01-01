import Foundation

public enum CoreError: Error, Equatable, Sendable {
    case invalidContent(String)
    case invalidScore
    case invalidAnswer
    case optionAlreadyUsed
    case invalidSnapshot
    case sessionEnded
    case playbackLimitReached
}

public enum ContentReview: String, Codable, Sendable {
    case pending, blindReviewed, humanCalibrated
}

public struct ContentProvenance: Codable, Sendable {
    public var reference: String
    public var edition: String
    public var rights: String
    public var descriptor: String
    public var review: ContentReview

    public init(reference: String, edition: String, rights: String, descriptor: String, review: ContentReview) {
        self.reference = reference
        self.edition = edition
        self.rights = rights
        self.descriptor = descriptor
        self.review = review
    }
}

public struct ExamPassage: Codable, Sendable {
    public var id: String
    public var germanText: String
    /// Nil for text material; for listening, the expected duration of the original recording.
    public var audioSeconds: Double?

    public init(id: String, germanText: String, audioSeconds: Double? = nil) {
        self.id = id
        self.germanText = germanText
        self.audioSeconds = audioSeconds
    }
}

public struct ExamOption: Codable, Sendable {
    public var id: String
    public var germanText: String

    public init(id: String, germanText: String) {
        self.id = id
        self.germanText = germanText
    }
}

public struct Evidence: Codable, Sendable {
    public var quote: String
    public var audioSecond: Double?

    public init(quote: String, audioSecond: Double? = nil) {
        self.quote = quote
        self.audioSecond = audioSecond
    }
}

public struct ObjectiveItem: Codable, Sendable {
    public var id: String
    public var germanPrompt: String
    public var optionIDs: [String]
    public var correctOptionID: String
    public var passageID: String
    public var evidence: Evidence
    public var explanation: [String: String]
    public var distractorReasons: [String: String]

    public init(id: String, germanPrompt: String, optionIDs: [String], correctOptionID: String,
                passageID: String, evidence: Evidence, explanation: [String: String],
                distractorReasons: [String: String]) {
        self.id = id
        self.germanPrompt = germanPrompt
        self.optionIDs = optionIDs
        self.correctOptionID = correctOptionID
        self.passageID = passageID
        self.evidence = evidence
        self.explanation = explanation
        self.distractorReasons = distractorReasons
    }

    /// Feedback only. Exam prompts, choices and evidence are always German.
    public func localizedExplanation(locale: String) -> String? {
        explanation[locale] ?? explanation[String(locale.split(separator: "-").first ?? "")] ?? explanation["de"]
    }
}

public struct ObjectivePart: Codable, Sendable {
    public var number: Int
    public var passages: [ExamPassage]
    public var options: [ExamOption]
    public var items: [ObjectiveItem]

    public init(number: Int, passages: [ExamPassage], options: [ExamOption], items: [ObjectiveItem]) {
        self.number = number
        self.passages = passages
        self.options = options
        self.items = items
    }
}

public struct ObjectiveExam: Codable, Sendable {
    public var id: String
    /// Bump whenever item definitions, correct answers, or timing rules change.
    public var revision: Int
    public var module: ExamModule
    public var source: ContentProvenance
    public var parts: [ObjectivePart]

    public init(id: String, revision: Int, module: ExamModule, source: ContentProvenance, parts: [ObjectivePart]) {
        self.id = id
        self.revision = revision
        self.module = module
        self.source = source
        self.parts = parts
    }

    /// Structural validation, not a judgment of language level or semantic correctness.
    /// Only scored items are included here; worked examples belong to the presentation layer.
    public func validate() throws {
        guard module == .lesen || module == .hoeren else { throw CoreError.invalidContent("Not an objective module") }
        guard nonblank(id), revision > 0,
              [source.reference, source.edition, source.rights, source.descriptor].allSatisfy(nonblank)
        else { throw CoreError.invalidContent("Missing identity or provenance") }
        let counts = module == .lesen ? [9, 6, 6, 6, 3] : [10, 6, 6, 8]
        guard parts.map(\.number) == Array(1...counts.count) else {
            throw CoreError.invalidContent("Part order or count")
        }
        var ids = Set<String>()
        for (part, count) in zip(parts, counts) {
            guard part.items.count == count, !part.passages.isEmpty else {
                throw CoreError.invalidContent("Item or passage count in part \(part.number)")
            }
            for id in part.passages.map(\.id) + part.options.map(\.id) + part.items.map(\.id) {
                guard nonblank(id), ids.insert(id).inserted else { throw CoreError.invalidContent("Duplicate or empty ID") }
            }
            let passages = Dictionary(uniqueKeysWithValues: part.passages.map { ($0.id, $0) })
            let options = Dictionary(uniqueKeysWithValues: part.options.map { ($0.id, $0) })
            guard part.options.allSatisfy({ nonblank($0.germanText) }) else {
                throw CoreError.invalidContent("Empty option")
            }
            for passage in part.passages {
                guard nonblank(passage.germanText) else { throw CoreError.invalidContent("Empty source") }
                if module == .hoeren {
                    guard let duration = passage.audioSeconds, duration.isFinite, duration > 0 else {
                        throw CoreError.invalidContent("Invalid audio duration")
                    }
                } else if passage.audioSeconds != nil {
                    throw CoreError.invalidContent("Unexpected audio")
                }
            }
            let sharedCount: Int? = module == .lesen ? [4, 8, nil, 7, 7][part.number - 1] : (part.number == 3 ? 3 : nil)
            if let sharedCount {
                guard options.count == sharedCount,
                      part.items.allSatisfy({ Set($0.optionIDs) == Set(options.keys) }) else {
                    throw CoreError.invalidContent("Invalid shared option pool")
                }
            }
            if singleUse(part: part.number) {
                guard Set(part.items.map(\.correctOptionID)).count == count else {
                    throw CoreError.invalidContent("Repeated correct option in single-use pool")
                }
            }
            if module == .hoeren {
                let expectedPassages = part.number == 1 ? 5 : 1
                guard passages.count == expectedPassages else { throw CoreError.invalidContent("Listening passage count") }
                if part.number == 1 {
                    let pairs = stride(from: 0, to: count, by: 2).map { i in
                        (part.items[i].passageID, part.items[i + 1].passageID)
                    }
                    guard pairs.allSatisfy({ $0.0 == $0.1 }),
                          Set(pairs.map { $0.0 }) == Set(passages.keys) else {
                        throw CoreError.invalidContent("Listening passage pairing")
                    }
                }
            }
            var usedOptions = Set<String>()
            var usedPassages = Set<String>()
            for (index, item) in part.items.enumerated() {
                let choices = Set(item.optionIDs)
                let expected = sharedCount ?? (module == .hoeren && part.number == 1 && index % 2 == 0 ? 2 : 3)
                guard nonblank(item.germanPrompt), choices.count == expected,
                      item.optionIDs.count == expected, choices.isSubset(of: Set(options.keys)),
                      choices.contains(item.correctOptionID) else {
                    throw CoreError.invalidContent("Invalid choices in \(item.id)")
                }
                if sharedCount == nil && !usedOptions.isDisjoint(with: choices) {
                    throw CoreError.invalidContent("Independent choice IDs reused")
                }
                usedOptions.formUnion(choices)
                guard let passage = passages[item.passageID],
                      nonblank(item.evidence.quote), passage.germanText.contains(item.evidence.quote) else {
                    throw CoreError.invalidContent("Unresolved evidence in \(item.id)")
                }
                usedPassages.insert(passage.id)
                if module == .hoeren {
                    guard let cue = item.evidence.audioSecond, let duration = passage.audioSeconds,
                          cue.isFinite, cue >= 0, cue < duration else {
                        throw CoreError.invalidContent("Invalid audio cue")
                    }
                } else if item.evidence.audioSecond != nil {
                    throw CoreError.invalidContent("Unexpected audio cue")
                }
                guard let german = item.explanation["de"], let english = item.explanation["en"],
                      nonblank(german), nonblank(english), item.explanation.values.allSatisfy(nonblank),
                      Set(item.distractorReasons.keys) == choices.subtracting([item.correctOptionID]),
                      item.distractorReasons.values.allSatisfy(nonblank) else {
                    throw CoreError.invalidContent("Missing feedback or distractor rationale")
                }
            }
            guard usedOptions == Set(options.keys), module != .hoeren || usedPassages == Set(passages.keys) else {
                throw CoreError.invalidContent("Unreferenced scored material")
            }
        }
    }

    func singleUse(part: Int) -> Bool {
        module == .lesen && [2, 4, 5].contains(part)
    }

    func item(_ id: String) -> (ObjectivePart, ObjectiveItem)? {
        for part in parts {
            if let item = part.items.first(where: { $0.id == id }) { return (part, item) }
        }
        return nil
    }

    func playbackCap(_ passageID: String) -> Int? {
        guard module == .hoeren, let part = parts.first(where: { $0.passages.contains { $0.id == passageID } })
        else { return nil }
        return [1, 2, 1, 2][part.number - 1]
    }
}

private func nonblank(_ value: String) -> Bool {
    !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

public struct ObjectiveScore: Equatable, Sendable {
    public let correct: Int
    public var points: Int { (correct * 333 + 50) / 100 }
    public var passed: Bool { points >= 60 }

    public init(correct: Int) throws {
        guard (0...30).contains(correct) else { throw CoreError.invalidScore }
        self.correct = correct
    }
}

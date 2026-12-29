public enum ExamModule: String, CaseIterable, Codable, Sendable {
    case lesen, hoeren, schreiben, sprechen

    /// Standard adult exam duration. Listening duration is approximate.
    /// The speaking duration refers to the pair exam.
    public var durationMinutes: Int {
        switch self {
        case .lesen: 65
        case .hoeren: 40
        case .schreiben: 75
        case .sprechen: 15
        }
    }

    public var partCount: Int {
        switch self {
        case .lesen: 5
        case .hoeren: 4
        case .schreiben, .sprechen: 2
        }
    }

    /// Additional speaking preparation time, separate from exam duration.
    public var preparationMinutes: Int {
        self == .sprechen ? 15 : 0
    }
}

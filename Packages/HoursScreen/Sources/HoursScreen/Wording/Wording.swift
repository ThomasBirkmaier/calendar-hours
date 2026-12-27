/// The words of the app.
///
/// It speaks English whatever the language of the device. Every sentence stands here once. Each
/// subject has a file and an enum of its own.
enum Wording {
    /// Stands in the place of a figure that does not exist.
    static let noFigure = "–"
    /// Stands beside a title or a calendar without an event in this year.
    static let noneThisYear = "none this year"

    /// Returns a sentence for VoiceOver, such as “October: actual 152.8 hours, target 151.2 hours”,
    /// or only its subject when there is nothing to say about it.
    static func sentence(_ subject: String, _ statements: [String?]) -> String {
        let said = joined(statements)
        return said.isEmpty ? subject : "\(subject): \(said)"
    }

    /// Returns sentences about the same subject as a single one, which names it only once.
    static func sentence(_ subject: String, joining sentences: [String]) -> String {
        let statements = sentences.filter { $0 != subject }
            .map { String($0.trimmingPrefix("\(subject): ")) }
        return sentence(subject, statements)
    }

    /// Returns words one after the other, such as “3 on site, 2 home”, without those that are
    /// absent.
    static func joined(_ words: [String?]) -> String {
        words.compactMap(\.self).joined(separator: ", ")
    }

    /// Returns a count for VoiceOver, such as “3 weekdays this year” or “45 hours this year”.
    static func thisYear(_ count: String) -> String { "\(count) this year" }

    /// Returns how many more there are than those that are named, such as “+3”.
    static func more(_ number: String) -> String { "+\(number)" }

    /// Returns the start of a text whose end has no room, such as “Project m…”.
    static func cut(_ start: String) -> String { "\(start)…" }

    /// Returns names as a list, such as “Office”, “Office and Vacation” or
    /// “Office, Vacation and Holidays”.
    static func list(_ names: [String]) -> String {
        let last = names.suffix(1)
        let others = names.dropLast().joined(separator: ", ")
        return ([others].filter { !$0.isEmpty } + last).joined(separator: " and ")
    }
}

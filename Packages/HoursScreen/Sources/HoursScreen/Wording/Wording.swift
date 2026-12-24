/// The words of the app.
///
/// It speaks English whatever the language of the device. Every sentence stands here once. Each
/// subject has a file and an enum of its own.
enum Wording {
    /// Returns a sentence for VoiceOver, such as “October: actual 152.8 hours, target 151.2 hours”,
    /// or only its subject when there is nothing to say about it.
    static func sentence(_ subject: String, _ statements: [String]) -> String {
        statements.isEmpty ? subject : "\(subject): \(statements.joined(separator: ", "))"
    }

    /// Returns names as a list, such as “Office”, “Office and Vacation” or
    /// “Office, Vacation and Holidays”.
    static func list(_ names: [String]) -> String {
        let last = names.suffix(1)
        let others = names.dropLast().joined(separator: ", ")
        return ([others].filter { !$0.isEmpty } + last).joined(separator: " and ")
    }
}

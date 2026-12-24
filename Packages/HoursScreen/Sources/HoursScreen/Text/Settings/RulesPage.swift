/// How the app counts, in a few lines.
public struct RulesPage: Hashable, Sendable {
    /// The rules from the top to the bottom.
    public let lines: [RuleLine]

    /// Creates the page, which is the same for everyone.
    public init() {
        typealias Words = Wording.Rules
        lines = [
            RuleLine(sign: .work, text: Words.work),
            RuleLine(sign: .onSite, text: Words.onSite),
            RuleLine(sign: .atHome, text: Words.atHome),
            RuleLine(sign: .dayOff, text: Words.dayOff),
            RuleLine(sign: .today, text: Words.today),
        ]
    }
}

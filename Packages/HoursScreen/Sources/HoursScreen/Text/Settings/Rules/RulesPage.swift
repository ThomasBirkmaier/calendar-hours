/// How the app counts, in a few lines.
public struct RulesPage: Hashable, Sendable {
    /// The rules from the top to the bottom.
    public let lines: [RuleLine]

    /// Creates the page, which says something about days on site only to somebody who uses them.
    init(_ facts: Facts) {
        typealias Words = Wording.Rules
        let days =
            facts.countsDaysOnSite
            ? [
                RuleLine(sign: .onSite, text: Words.onSite),
                RuleLine(sign: .atHome, text: Words.atHome),
                RuleLine(sign: .dayOff, text: Words.dayOffOnSite),
            ] : [RuleLine(sign: .dayOff, text: Words.dayOff)]
        lines =
            [RuleLine(sign: .work, text: Words.work)] + days
            + [
                RuleLine(sign: .target, text: Words.target),
                RuleLine(sign: .today, text: Words.today),
            ]
    }
}

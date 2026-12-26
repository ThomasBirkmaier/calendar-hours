/// A rule by which the app counts.
public struct RuleLine: Hashable, Sendable, Identifiable {
    /// What stands in front of a rule, as the picture draws it.
    public enum Sign: Hashable, Sendable {
        /// Two blocks with a break between them.
        case work
        /// A day on site.
        case onSite
        /// A day at home.
        case atHome
        /// A day off.
        case dayOff
        /// A week with a line above it, and beside it one that has reached its target.
        case target
        /// The place of today on a bar of hours.
        case today
    }

    /// The sign in front of the rule.
    public let sign: Sign
    /// The rule.
    public let text: String

    /// The sign, because each rule has its own.
    public var id: Sign { sign }
}

/// The attendance rate that the user wants to reach in every month.
public struct OnSiteGoal: Hashable, Sendable {
    /// The rates that can be a goal, in whole percent.
    public static let allowed = 1...100

    /// The rate in whole percent.
    public let percent: Int

    /// Creates a goal, or nil when the rate is not allowed.
    public init?(percent: Int) {
        guard Self.allowed.contains(percent) else { return nil }
        self.percent = percent
    }
}

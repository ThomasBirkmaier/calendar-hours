/// The weekly targets and the months from whose first day they apply.
public struct WeeklyTargets: Hashable, Sendable {
    private static let hoursInWeek = 168

    /// The least and the most that a weekly target can ask for: nothing and every hour of a week.
    public static let allowed: ClosedRange<Duration> = .zero ... .hours(hoursInWeek)

    /// The weekly target that applies from each start month.
    public private(set) var byStartMonth: [Month: Duration] = [:]

    /// Creates a list without a weekly target.
    public init() {}

    init(byStartMonth targets: [Month: Duration]) {
        byStartMonth = targets
    }

    /// Sets the weekly target that applies from the first day of a month.
    ///
    /// - Parameters:
    ///   - target: The new weekly target.
    ///   - month: The month from whose first day the target applies. A target that already starts
    ///     with this month is replaced.
    /// - Throws: `WeeklyTargetError` when the target lies outside `allowed`.
    public mutating func set(
        _ target: Duration,
        from month: Month,
    ) throws(WeeklyTargetError) {
        guard Self.allowed.contains(target) else { throw .outsideAllowedRange }
        byStartMonth[month] = target
    }

    /// Removes the weekly target that starts with a month, so the one before it applies longer.
    public mutating func remove(from month: Month) {
        byStartMonth[month] = nil
    }

    /// Returns the weekly target that applies on a day, or nil before the first start month.
    public func target(on day: Day) -> Duration? {
        let month = day.month
        return byStartMonth.filter { $0.key <= month }.max { $0.key < $1.key }?.value
    }
}

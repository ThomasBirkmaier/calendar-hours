/// The weekly targets and the months from whose first day they apply.
public struct WeeklyTargets: Hashable, Sendable {
    private static let hoursInWeek = 168

    /// The least and the most that a weekly target can ask for: nothing and every hour of a week.
    public static let allowed: ClosedRange<Duration> = .zero ... .hours(hoursInWeek)

    /// The weekly target that applies from each start month.
    public let byStartMonth: [Month: Duration]

    /// Creates the list from targets by their start month and leaves out those not allowed.
    init(byStartMonth targets: [Month: Duration]) {
        byStartMonth = targets.filter { Self.allowed.contains($0.value) }
    }

    /// Returns the weekly target that applies on a day, or nil before the first start month.
    public func target(on day: Day) -> Duration? {
        let month = day.month
        return byStartMonth.filter { $0.key <= month }.max { $0.key < $1.key }?.value
    }
}

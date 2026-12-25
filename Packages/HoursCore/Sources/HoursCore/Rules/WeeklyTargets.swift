/// The weekly targets and the months from whose first day they apply.
public struct WeeklyTargets: Hashable, Sendable {
    private static let hoursInWeek = 168
    private static let stepsInHour = 10

    /// The least and the most that a weekly target can ask for: nothing and every hour of a week.
    public static let range: ClosedRange<Duration> = .zero ... .hours(hoursInWeek)
    /// The step in which a weekly target can be set, a tenth of an hour.
    public static let step: Duration = .hours(1) / stepsInHour

    /// The weekly target that applies from each start month, the earliest one also before it.
    public let byStartMonth: [Month: Duration]

    /// Creates the list from targets by their start month and leaves out those not allowed.
    init(byStartMonth targets: [Month: Duration]) {
        byStartMonth = targets.filter { Self.seconds(of: $0.value) != nil }
    }

    /// Returns a weekly target in whole seconds, or nil when it cannot be set.
    ///
    /// Tenths of an hour that come from a decimal number miss the whole second by a trace.
    static func seconds(of target: Duration) -> Int? {
        guard range.contains(target) else { return nil }
        let seconds = Int((target / .seconds(1)).rounded())
        return seconds.isMultiple(of: Int(step.components.seconds)) ? seconds : nil
    }

    /// Returns the weekly target that applies on a day, or nil without any target.
    ///
    /// The earliest one also applies before its month. The user has said how many hours a week asks
    /// for, and nobody has said that it was ever different.
    public func target(on day: Day) -> Duration? {
        let month = day.month
        let begun = byStartMonth.filter { $0.key <= month }.max { $0.key < $1.key }
        return (begun ?? byStartMonth.min { $0.key < $1.key })?.value
    }
}

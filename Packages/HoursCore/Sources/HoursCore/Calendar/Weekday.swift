/// A day of the week, from Monday to Sunday.
public enum Weekday: Int, CaseIterable, Sendable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    /// The number of days on which a weekly target is worked off, Monday to Friday.
    static let workingDayCount = 5

    /// Whether the weekly target asks for work on this day.
    public var isWorkingDay: Bool {
        rawValue < Self.workingDayCount
    }

    init(daysSinceMonday days: Int) {
        let count = Self.allCases.count
        self = Self.allCases[(days % count + count) % count]
    }
}

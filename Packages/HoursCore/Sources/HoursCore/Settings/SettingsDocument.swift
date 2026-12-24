public import Foundation

/// Everything that the user has set, in a form that devices exchange and merge.
///
/// Each single choice carries its own time. When two devices changed different choices without a
/// connection, both changes survive; of two changes to the same choice, the later one does.
public struct SettingsDocument: Codable, Hashable, Sendable {
    private var roles: [CalendarDescription: Stamped<CalendarRole?>] = [:]
    private var titles: [TitleList: [EventTitle: Stamped<Bool>]] = [:]
    private var targets: [Month: Stamped<Duration?>] = [:]

    /// The calendars that have a role, whether this device has them or not.
    public var assignedCalendars: [CalendarDescription: CalendarRole] {
        roles.compactMapValues(\.value)
    }

    /// The weekly targets.
    public var weeklyTargets: WeeklyTargets {
        WeeklyTargets(byStartMonth: targets.compactMapValues(\.value))
    }

    /// Creates a document without any choice.
    public init() {}

    /// Returns the titles that the user has selected for a list.
    public func titles(in list: TitleList) -> Set<EventTitle> {
        Set(titles[list, default: [:]].filter(\.value.value).keys)
    }

    /// Gives a calendar a role, or takes its role away with nil.
    public mutating func assign(
        _ role: CalendarRole?,
        to calendar: CalendarDescription,
        at time: Date,
    ) {
        roles[calendar] = Stamped(role, changed: time)
    }

    /// Selects a title for a list, or clears its selection.
    public mutating func select(
        _ title: EventTitle,
        in list: TitleList,
        isSelected: Bool,
        at time: Date,
    ) {
        titles[list, default: [:]][title] = Stamped(isSelected, changed: time)
    }

    /// Sets the weekly target that applies from the first day of a month.
    ///
    /// - Throws: `WeeklyTargetError` when the target lies outside `WeeklyTargets.allowed`.
    public mutating func setTarget(
        _ target: Duration,
        from month: Month,
        at time: Date,
    ) throws(WeeklyTargetError) {
        guard WeeklyTargets.allowed.contains(target) else { throw .outsideAllowedRange }
        targets[month] = Stamped(target, changed: time)
    }

    /// Removes the weekly target that starts with a month, so the one before it applies longer.
    public mutating func removeTarget(from month: Month, at time: Date) {
        targets[month] = Stamped(nil, changed: time)
    }

    /// Returns this document with the later choice of both documents for each single setting.
    public func merged(with other: Self) -> Self {
        var result = self
        result.roles.merge(other.roles) { $0.merged(with: $1) }
        result.targets.merge(other.targets) { $0.merged(with: $1) }
        result.titles.merge(other.titles) { own, others in
            own.merging(others) { $0.merged(with: $1) }
        }
        return result
    }
}

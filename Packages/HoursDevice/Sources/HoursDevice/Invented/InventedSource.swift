import Foundation
public import HoursCore

/// Calendars with invented events, for previews, UI tests and screenshots.
///
/// The same day always gives the same events, and nothing of the device is read.
public actor InventedSource: CalendarSource {
    /// The title of the invented commutes.
    static let commute = "Office commute"
    /// The title of the invented holiday.
    static let holiday = "Public holiday"

    /// The seconds of 40 hours.
    private static let weeklyTarget = 144_000
    private static let onSiteGoal = 60

    /// Whether the app may read the events at the moment.
    public private(set) var access: CalendarAccess

    private let today: Day
    private let answer: CalendarAccess
    private let center = NotificationCenter()
    private let accessChanged = Notification.Name("InventedAccessChanged")

    /// The calendars that hold events, none without access.
    public var calendars: [DeviceCalendar] {
        access == .granted ? InventedCalendar.allCases.map(\.onDevice) : []
    }

    /// Creates the source.
    ///
    /// - Parameters:
    ///   - today: The day around which the vacation and the holiday lie.
    ///   - access: The access at the start.
    ///   - answer: What the user answers when the access is undecided and the app asks for it.
    public init(
        today: Day,
        access: CalendarAccess = .granted,
        answer: CalendarAccess = .granted,
    ) {
        self.today = today
        self.access = access
        self.answer = answer
    }

    /// Returns settings that fit the invented calendars.
    ///
    /// They are older than every change that a user makes.
    ///
    /// - Throws: `WeeklyTargetError` when the invented weekly target is not allowed.
    public static func settings(today: Day) throws(WeeklyTargetError) -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: InventedCalendar.work.description, at: .distantPast)
        settings.assign(.vacation, to: InventedCalendar.vacation.description, at: .distantPast)
        settings.assign(.holidays, to: InventedCalendar.holidays.description, at: .distantPast)
        settings.select(EventTitle(commute), in: .commute, isSelected: true, at: .distantPast)
        settings.select(EventTitle(holiday), in: .holidays, isSelected: true, at: .distantPast)
        if let goal = OnSiteGoal(percent: onSiteGoal) {
            settings.setOnSiteGoal(goal, at: .distantPast)
        }
        let start = Month(1, of: today.month.year - 1)
        try settings.setTarget(.seconds(weeklyTarget), from: start, at: .distantPast)
        return settings
    }

    /// Gives the answer of the user, unless the access is decided.
    ///
    /// - Returns: The access after the answer.
    public func requestAccess() -> CalendarAccess {
        if access == .undecided {
            access = answer
            center.post(name: accessChanged, object: nil)
        }
        return access
    }

    /// Returns the events that touch a range of days, none without access.
    public func events(on days: ClosedRange<Day>, clock: DayClock) -> [CalendarEvent] {
        guard access == .granted else { return [] }
        return days.flatMap { InventedDay(day: $0, today: today, clock: clock).events }
    }

    /// Returns a stream that says when the access has changed.
    nonisolated public func changes() -> AsyncStream<Void> {
        center.signals(of: accessChanged)
    }
}

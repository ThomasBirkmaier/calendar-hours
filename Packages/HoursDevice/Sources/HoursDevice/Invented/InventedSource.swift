public import CoreGraphics
import Foundation
public import HoursCore
import Synchronization

/// Calendars with invented events, for previews, UI tests and screenshots.
///
/// The same day always gives the same events, and nothing of the device is read.
public actor InventedSource: CalendarSource {
    /// The title of the invented commutes.
    static let commute = "Train"
    /// The title of the invented sick days.
    static let sickness = "Sick"

    /// The seconds of 40 hours, and those of 36 hours.
    private static let (firstTarget, target) = (144_000, 129_600)
    /// How many months the target of now has applied.
    private static let monthsOfTarget = 3
    private static let onSiteGoal = 60
    private static let halfDay: TimeInterval = 43_200

    private let decision: Mutex<CalendarAccess>
    private let today: Day
    private let answer: CalendarAccess
    private let work: String
    private let center = NotificationCenter()
    private let accessChanged = Notification.Name("InventedAccessChanged")

    /// Whether the app may read the events at the moment.
    nonisolated public var access: CalendarAccess {
        decision.withLock(\.self)
    }

    /// Creates the source.
    ///
    /// - Parameters:
    ///   - today: The day around which the weeks lie.
    ///   - access: The access at the start.
    ///   - answer: What the user answers when the access is undecided and the app asks for it.
    ///   - work: The name of the calendar for work, or nil for the one that the settings mean.
    public init(
        today: Day,
        access: CalendarAccess = .granted,
        answer: CalendarAccess = .granted,
        work: String? = nil,
    ) {
        self.today = today
        decision = Mutex(access)
        self.answer = answer
        self.work = work ?? InventedCalendar.office.rawValue
    }

    /// Returns settings that fit the invented calendars.
    ///
    /// They are older than every change that a user makes.
    ///
    /// - Throws: `WeeklyTargetError` when the invented weekly target is not allowed.
    public static func settings(today: Day) throws(WeeklyTargetError) -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: InventedCalendar.office.description, at: .distantPast)
        settings.assign(.vacation, to: InventedCalendar.vacation.description, at: .distantPast)
        settings.assign(.holidays, to: InventedCalendar.holidays.description, at: .distantPast)
        settings.select(EventTitle(commute), in: .commute, isSelected: true, at: .distantPast)
        settings.select(EventTitle(sickness), in: .sickness, isSelected: true, at: .distantPast)
        for day in InventedHoliday.allCases {
            settings.select(day.title, in: .holidays, isSelected: day.isOff, at: .distantPast)
        }
        if let goal = OnSiteGoal(percent: onSiteGoal) {
            settings.setOnSiteGoal(goal, at: .distantPast)
        }
        let start = Month(1, of: today.month.year - 1)
        try settings.setTarget(.seconds(firstTarget), from: start, at: .distantPast)
        let change = monthOfChange(today: today)
        try settings.setTarget(.seconds(target), from: change, at: .distantPast)
        return settings
    }

    /// Returns the first month with the target of today.
    static func monthOfChange(today: Day) -> Month {
        today.month.advanced(by: -monthsOfTarget)
    }

    /// Gives the answer of the user, unless the access is decided.
    ///
    /// - Returns: The access after the answer.
    public func requestAccess() -> CalendarAccess {
        if access == .undecided {
            decision.withLock { $0 = answer }
            center.post(name: accessChanged, object: nil)
        }
        return access
    }

    /// Returns the access, the calendars and the events of some days, always at noon of today.
    public func snapshot(of days: [ClosedRange<Day>], clock: DayClock) -> Snapshot {
        Snapshot(
            of: days,
            clock: clock,
            at: clock.start(of: today) + Self.halfDay,
            in: InventedStore(access: access, today: today, work: work),
        )
    }

    /// Returns the colours of the invented calendars.
    public func colors() -> [CalendarID: CGColor] {
        InventedCalendar.allCases.reduce(into: [:]) { $0[$1.onDevice.id] = $1.color }
    }

    /// Returns a stream that says when the access has changed.
    nonisolated public func changes() -> AsyncStream<Void> {
        center.signals(of: accessChanged)
    }
}

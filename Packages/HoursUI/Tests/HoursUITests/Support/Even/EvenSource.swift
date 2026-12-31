import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import Synchronization

/// Calendars in which nearly every week is alike, so that a test knows its numbers: 41.3 hours and
/// three of five days on site.
///
/// `EvenDay` has the few weeks that differ.
///
/// The same day always gives the same events, and it is always asked at noon of today.
final class EvenSource: CalendarSource {
    /// The title of the holiday.
    static let holiday = "Public holiday"

    private let decision: Mutex<CalendarAccess>
    private let today: Day
    private let (signals, signal) = AsyncStream.makeStream(of: Void.self)

    var access: CalendarAccess { decision.withLock(\.self) }

    /// Creates the source.
    ///
    /// - Parameters:
    ///   - today: The day around which the vacation and the holiday lie.
    ///   - access: The access at the start.
    init(today: Day, access: CalendarAccess = .granted) {
        self.today = today
        decision = Mutex(access)
    }

    /// Returns settings that fit the calendars and are older than every change of a test.
    ///
    /// - Throws: `WeeklyTargetError` when the weekly target is not allowed.
    static func settings(today: Day) throws(WeeklyTargetError) -> SettingsDocument {
        var settings = SettingsDocument()
        settings.assign(.work, to: EvenCalendar.work.description, at: .distantPast)
        settings.assign(.vacation, to: EvenCalendar.vacation.description, at: .distantPast)
        settings.assign(.holidays, to: EvenCalendar.holidays.description, at: .distantPast)
        settings.assign(.commute, to: EvenCalendar.commute.description, at: .distantPast)
        settings.select(EventTitle(holiday), in: .holidays, isSelected: true, at: .distantPast)
        if let goal = OnSiteGoal(percent: 60) { settings.setOnSiteGoal(goal, at: .distantPast) }
        let start = Month(1, of: today.month.year - 1)
        try settings.setTarget(.seconds(40 * 3_600), from: start, at: .distantPast)
        return settings
    }

    /// Allows the access when it is still undecided.
    func requestAccess() -> CalendarAccess {
        if access == .undecided {
            decision.withLock { $0 = .granted }
            signal.yield()
        }
        return access
    }

    /// Takes the access away, as the person can do in the settings of the system.
    func denyAccess() {
        decision.withLock { $0 = .denied }
        signal.yield()
    }

    /// Grants the access in the settings of the system, which tell the app nothing of it.
    func grantAccess() {
        decision.withLock { $0 = .granted }
    }

    func snapshot(of days: [ClosedRange<Day>], clock: DayClock) -> Snapshot {
        let noon = clock.start(of: today) + 43_200
        return Snapshot(
            of: days,
            clock: clock,
            at: noon,
            in: EvenStore(access: access, today: today),
        )
    }

    func colors() -> [CalendarID: CGColor] {
        EvenCalendar.allCases.reduce(into: [:]) { $0[$1.onDevice.id] = $1.color }
    }

    func changes() -> AsyncStream<Void> { signals }

    deinit {
        signal.finish()
    }
}

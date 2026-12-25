import HoursCore
import Synchronization

extension Scenario {
    /// All that a reading depends on.
    private struct Question: Hashable {
        let today: Day
        let clock: DayClock
        let access: CalendarAccess
        let calendars: [String]
        let events: [CalendarEvent]
        let settings: SettingsDocument
    }

    /// The readings that are known.
    ///
    /// The evaluation of a year takes longer than most of what is looked at in it, and many tests
    /// ask for the same one again and again.
    private static let known = Mutex<[Question: Reading]>([:])

    /// The reading of a look at the calendars, which covers at least the year of today.
    var reading: Reading {
        let question = Question(
            today: today,
            clock: clock,
            access: access,
            calendars: calendars,
            events: events,
            settings: settings,
        )
        if let answer = Self.known.withLock({ $0[question] }) { return answer }
        let snapshot = Snapshot(
            of: Period(.week, containing: today).daysToRead(today: today),
            clock: clock,
            at: time,
            in: store,
        )
        let new = Reading(snapshot, settings: settings)
        Self.known.withLock { $0[question] = new }
        return new
    }
}

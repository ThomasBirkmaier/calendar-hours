import EventKit
import Foundation
import HoursCore
import Testing

@testable import HoursDevice

/// Calendars and events of EventKit that exist only in memory.
///
/// The store is never asked for an event and never saves one, so the calendars of the computer that
/// runs the tests stay untouched and it does not matter whether the tests may read them.
struct DraftCalendars {
    let work: EKCalendar
    let vacation: EKCalendar
    private let store = EKEventStore()

    init() {
        work = EKCalendar(for: .event, eventStore: store)
        work.title = "Office"
        vacation = EKCalendar(for: .event, eventStore: store)
        vacation.title = "Vacation"
    }

    /// Returns a new event of an hour from 09:00 on Monday, or on all of a day.
    func event(
        _ title: String,
        on day: Day = .monday,
        in calendar: EKCalendar? = nil,
        isAllDay: Bool = false,
    ) -> EKEvent {
        let event = EKEvent(eventStore: store)
        event.calendar = calendar ?? work
        event.title = title
        event.startDate = DayClock.current.time(on: day, 9)
        event.endDate = DayClock.current.time(on: day, 10)
        event.isAllDay = isAllDay
        return event
    }

    /// Returns the evaluation of events for the week from 11 to 17 January 2027, in which “Office”
    /// has the role work, “Vacation” the role vacation, “Commute” is a commute title and a weekly
    /// target of 40 h applies.
    func evaluation(of events: [EKEvent]) throws -> Evaluation {
        let calendars = [work, vacation].map(DeviceCalendar.init)
        var settings = SettingsDocument()
        for (calendar, role) in zip(calendars, [CalendarRole.work, .vacation]) {
            settings.assign(role, to: calendar.description, at: .now)
        }
        settings.select(EventTitle("Commute"), in: .commute, isSelected: true, at: .now)
        try settings.setTarget(.seconds(144_000), from: .january2027, at: .now)
        let assignment = CalendarAssignment(settings, calendars: calendars)
        return Evaluation(
            of: Period.week.days,
            events: events.compactMap { CalendarEvent($0, clock: .current) },
            rules: EvaluationRules(settings, calendars: assignment),
            clock: .current,
        )
    }

    /// Returns the figures that the week view shows for events.
    func week(of events: [EKEvent]) throws -> ReportText {
        let summary = try #require(evaluation(of: events).summary(of: .week))
        return ReportText(summary, format: HoursFormat(locale: Locale(identifier: "en")))
    }
}

extension EKEvent {
    /// Cancels the event, which only the server of a calendar can do otherwise.
    func cancel() {
        setValue(EKEventStatus.canceled.rawValue, forKey: #keyPath(EKEvent.status))
    }
}

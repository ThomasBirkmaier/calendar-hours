import EventKit
import Foundation
import HoursCore
import Testing

@testable import HoursDevice

@Suite("Events of EventKit")
struct DeviceEventTests {
    private let calendars = DraftCalendars()

    @Test
    func `a timed event keeps its calendar, title, start and end`() throws {
        let event = try #require(CalendarEvent(calendars.event("Review"), clock: .current))
        #expect(event.calendar == CalendarID(calendars.work.calendarIdentifier))
        #expect(event.title == EventTitle("Review"))
        let start = DayClock.current.time(on: .monday, 9)
        #expect(event.time == .timed(DateInterval(start: start, duration: 3_600)))
    }

    @Test
    func `an event without a time zone is not all-day`() throws {
        let floating = calendars.event("Running")
        floating.timeZone = nil
        let event = try #require(CalendarEvent(floating, clock: .current))
        let start = DayClock.current.time(on: .monday, 9)
        #expect(event.time == .timed(DateInterval(start: start, duration: 3_600)))
    }

    @Test
    func `an all-day event has whole days`() {
        let vacation = calendars.event("Vacation", isAllDay: true)
        #expect(CalendarEvent(vacation, clock: .current)?.time == .allDay(.monday ... .monday))
        vacation.endDate = DayClock.current.time(on: .wednesday, 9)
        #expect(CalendarEvent(vacation, clock: .current)?.time == .allDay(.monday ... .wednesday))
    }

    @Test
    func `an event without a calendar or a start is left out`() {
        let store = EKEventStore()
        #expect(CalendarEvent(EKEvent(eventStore: store), clock: .current) == nil)
    }

    @Test(arguments: [Day(28, in: Month(3, of: 2_027)), Day(31, in: Month(10, of: 2_027))])
    func `a day on which the clocks change is one day`(day: Day) {
        let next = DayClock.berlin.start(of: day.advanced(by: 1))
        for end in [next - 1, next] {
            let time = CalendarEvent.Time(
                from: DayClock.berlin.start(of: day),
                to: end,
                isAllDay: true,
                clock: .berlin,
            )
            #expect(time == .allDay(day...day))
        }
    }

    @Test
    func `an end before the start counts as the start`() {
        let start = DayClock.berlin.time(on: .monday, 9)
        for isAllDay in [true, false] {
            let time = CalendarEvent.Time(
                from: start,
                to: start - 100_000,
                isAllDay: isAllDay,
                clock: .berlin,
            )
            let instant = CalendarEvent.Time.timed(DateInterval(start: start, duration: 0))
            #expect(time == (isAllDay ? .allDay(.monday ... .monday) : instant))
        }
    }

    @Test
    func `a calendar is named by its title and account`() {
        let work = DeviceCalendar(HomeCalendar.make(from: calendars.work))
        #expect(work.id == CalendarID(calendars.work.calendarIdentifier))
        #expect(work.description == CalendarDescription(title: "Office", account: "Home"))
        let vacation = DeviceCalendar(calendars.vacation)
        #expect(vacation.description == CalendarDescription(title: "Vacation", account: ""))
    }
}

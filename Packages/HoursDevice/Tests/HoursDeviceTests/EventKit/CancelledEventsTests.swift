import EventKit
import HoursCore
import Testing

@Suite("Leave out cancelled events")
struct CancelledEventsTests {
    private let calendars = DraftCalendars()

    @Test
    func `[SR-d6056e19299d/AK-ds34] a cancelled work event holds no hours`() throws {
        let event = calendars.event("Project work")
        #expect(try calendars.week(of: [event]).actual == "1")
        event.cancel()
        #expect(try calendars.week(of: [event]).actual == "0")
    }

    @Test
    func `an event that its organizer has not confirmed counts`() throws {
        let event = calendars.event("Project work")
        event.setValue(EKEventStatus.tentative.rawValue, forKey: #keyPath(EKEvent.status))
        #expect(event.status == .tentative)
        #expect(try calendars.week(of: [event]).actual == "1")
    }

    @Test
    func `[SR-d6056e19299d/AK-h3pt] a cancelled vacation does not lower the target hours`() throws {
        let vacation = calendars.event(
            "Vacation",
            on: .wednesday,
            in: calendars.vacation,
            isAllDay: true,
        )
        #expect(try calendars.week(of: [vacation]).target == "32")
        vacation.cancel()
        #expect(try calendars.week(of: [vacation]).target == "40")
    }

    @Test
    func `[SR-d6056e19299d/AK-txd8] a cancelled commute makes no day on site`() throws {
        let work = calendars.event("Project work")
        let commute = calendars.event("Train", in: calendars.commute)
        #expect(try calendars.week(of: [work, commute]).attendance == "100")
        commute.cancel()
        #expect(try calendars.week(of: [work, commute]).attendance == "0")
    }

    @Test
    func `[SR-d6056e19299d/AK-wyb7] a day does not list a cancelled event`() throws {
        let review = calendars.event("Review")
        review.cancel()
        let evaluation = try calendars.evaluation(of: [calendars.event("Project work"), review])
        let record = try #require(evaluation.record(of: .monday))
        #expect(record.events.map(\.title) == [EventTitle("Project work")])
    }

    @Test
    func `[SR-b2fd07b05821/AK-kdxc] an event that is marked as free counts`() throws {
        let event = calendars.event("Project work")
        event.availability = .free
        #expect(try calendars.week(of: [event]).actual == "1")
    }
}

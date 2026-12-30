import Foundation
import HoursCore
import Testing

@Suite("Show the actual hours of the week")
struct ActualHoursTests {
    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-ssqn] the events of two days add up`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Project", on: .tuesday, at(13)..<at(15, 30))
        #expect(try week.actual == "5.5")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-pg3k] another calendar does not count`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Running", on: .monday, at(13)..<at(15), in: Scenario.training)
        #expect(try week.actual == "3")
    }

    @Test(arguments: [2_001, 2_099])
    mutating func `[SR-b2fd07b05821/AK-c7c2] past and future events both count`(year: Int) throws {
        let monday = Period(.week, containing: Day(1, in: Month(6, of: year))).days.lowerBound
        scenario.add("Project", on: monday, at(8)..<at(16))
        scenario.add("Project", on: monday.advanced(by: 3), at(8)..<at(16))
        #expect(try scenario.shows(.week, of: monday).actual == "16")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-xfw5] overlapping events count once`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Meeting", on: .monday, at(11)..<at(13))
        #expect(try week.actual == "4")
    }

    @Test
    mutating func `the order of the events makes no difference`() throws {
        scenario.add("Meeting", on: .monday, at(11)..<at(13))
        scenario.add("Project", on: .monday, at(9)..<at(12))
        #expect(try week.actual == "4")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-d7pq] an event that ends before its start is nothing`()
        throws
    {
        let start = scenario.clock.start(of: .monday)
        let time = CalendarEvent.Time(from: start, to: start.addingTimeInterval(-60))
        scenario.events = [
            .init(calendar: Scenario.work, title: EventTitle("Project"), time: time)
        ]
        #expect(try week.actual == "0")
        #expect(CalendarEvent.Time(from: .friday, to: .monday) == .allDay(.friday ... .friday))
    }

    @Test
    mutating func `an event inside another one adds nothing`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Meeting", on: .monday, at(10)..<at(11))
        #expect(try week.actual == "3")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-rskb] only the part inside the week counts`() throws {
        scenario.add("Project", on: .monday.advanced(by: -1), at(22)..<at(26))
        #expect(try week.actual == "2")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-pjyh] a Saturday counts`() throws {
        scenario.add("Project", on: .saturday, at(10)..<at(11))
        #expect(try week.actual == "1")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-frg4] an all-day event does not count`() throws {
        scenario.addAllDay("Trade fair", on: .monday ... .monday, in: Scenario.work)
        #expect(try week.actual == "0")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-bpy3] three minutes round up to a tenth`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(9, 3))
        #expect(try week.actual == "0.1")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-zcms] two work calendars overlap like one`() throws {
        scenario.addCalendar(Scenario.household, as: .work)
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Bookkeeping", on: .monday, at(11)..<at(13), in: Scenario.household)
        #expect(try week.actual == "4")
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-c4h4] every work calendar adds its hours`() throws {
        scenario.addCalendar(Scenario.household, as: .work)
        scenario.add("Project", on: .monday, at(9)..<at(12))
        scenario.add("Bookkeeping", on: .tuesday, at(9)..<at(11), in: Scenario.household)
        #expect(try week.actual == "5")
    }

    @Test
    mutating func `[SR-73bb906900a3/AK-r5x3] a calendar counts once it has its role`() throws {
        scenario.assign(nil, to: Scenario.work)
        scenario.add("Project", on: .monday, at(9)..<at(12))
        #expect(try week.actual == nil)
        scenario.assign(.work, to: Scenario.work)
        #expect(try week.actual == "3")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-bxcw] work on a day off counts`() throws {
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        scenario.add("Project", on: .wednesday, at(9)..<at(12))
        #expect(try week.actual == "3")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-bgky] work during a commute counts`() throws {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addCommute(on: [.monday])
        scenario.add("Project", on: .monday, at(7, 30)..<at(9))
        #expect(try week.actual == "1.5")
    }

    @Test
    mutating func `[SR-b2fd07b05821/AK-stn1] an event without end fills its week`() throws {
        let start = scenario.clock.start(of: .wednesday).addingTimeInterval(8 * 3_600)
        let end = scenario.clock.start(of: Day(1, in: Month(1, of: 9_999)))
        scenario.events = [
            .init(
                calendar: Scenario.work,
                title: EventTitle("Project"),
                time: .init(from: start, to: end),
            )
        ]
        #expect(try week.actual == "112")
    }
}

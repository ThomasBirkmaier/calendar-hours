import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The time with the commute below the opened hours of a week, a month and a year.
struct TimeWithCommuteTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Adds some work on Monday.
    private mutating func addWork(_ time: Range<Int>) {
        scenario.add("Project work", on: monday, time)
    }

    /// Adds some ways on Monday.
    private mutating func addWays(_ times: Range<Int>...) {
        for time in times { scenario.add("Train", on: monday, time, in: Scenario.commute) }
    }

    /// Goes to February 2027, which has 150 hours of work and 18 of commutes beside them.
    private mutating func addFebruary() {
        let february = Month(2, of: 2_027)
        scenario.today = february.first
        let days = february.days.filter(\.weekday.isWorkingDay)
        scenario.addWork(lasting: at(7, 30), on: days)
        for day in days.prefix(18) {
            scenario.add("Train", on: day, 0..<at(1), in: Scenario.commute)
        }
    }

    /// Returns the hours of this week, by default while they are open.
    private func hours(_ open: Place.Open? = .hours(.week)) -> HoursFigure {
        scenario.week(beside: open).hours
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-s75s] a break belongs to neither of both`() {
        addWork(at(8)..<at(12))
        addWays(at(7, 15)..<at(8), at(12)..<at(12, 45))
        #expect(hours().text == "4" && hours().withCommute == "5.5 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-zjn7] [SR-ffd7e36d99bb/AK-nkn3] no minute counts twice`()
        throws
    {
        addWork(at(7, 30)..<at(9))
        addWays(at(7)..<at(8))
        #expect(hours().text == "1.5" && hours().withCommute == "2 with commute")
        scenario.events = []
        addWork(at(8)..<at(12))
        addWays(at(9)..<at(10))
        // Both hours open by the same tap, and a target changes nothing about it.
        try scenario.setTarget(40)
        #expect(hours().text == "4" && hours().withCommute == "4 with commute")
        #expect(hours().step == .tap(.hours(.week)))
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-x8v8] without a commute there is none`() {
        addWork(at(8)..<at(12))
        #expect(hours().isOpen && hours().withCommute == nil)
        // A commute in another week belongs to that one and to its month.
        scenario.addCommute(on: monday.advanced(by: 7))
        #expect(hours().withCommute == nil)
        let month = scenario.row(.month, beside: .hours(.month))
        #expect(month.hours.withCommute == "4.8 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-j4bj] it is there only with the hours that are open`() {
        addWork(at(8)..<at(12))
        addWays(at(7)..<at(8))
        let opens: [Place.Open?] =
            [nil, .remaining, .settings(nil), .attendance(.week)]
            + Period.Unit.allCases.flatMap { [.hours($0), .others($0), .attendance($0)] }
        for open in opens {
            let page = scenario.home(after: [open.map(Step.tap)]).figures
            let hours = [page?.week.hours, page?.month.hours, page?.year.hours].compactMap(\.self)
            #expect(hours.count == 3)
            for figure in hours {
                let words = figure.isOpen ? "5 with commute" : nil
                #expect(figure.withCommute == words)
                #expect(figure.spoken.contains("with the commute 5 hours") == figure.isOpen)
            }
        }
        // The events of a day stand above the week, which stays open.
        let steps = [Step.tap(.hours(.week)), .day(monday)]
        let week = scenario.home(after: steps).figures?.week
        #expect(week?.hours.withCommute == "5 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-xnf1] a month has that of its own days`() {
        addFebruary()
        scenario.addCommute(on: Day(1, 3, 2_027))
        let hours = scenario.row(.month, beside: .hours(.month)).hours
        #expect(hours.text == "150" && hours.withCommute == "168 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-ggfm] the titles of work take its place until they close`() {
        addFebruary()
        let (open, work) = (Step.tap(.hours(.month)), Step.tap(.work(.month)))
        let hours = [[open, work], [open, work, work]]
            .map { scenario.home(after: $0).figures?.month.hours }
        #expect(hours.map { $0?.withCommute } == [nil, "168 with commute"])
        #expect(hours.map { $0?.spoken.contains("with the commute") } == [false, true])
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-myyt] a year has that of its own days`() {
        scenario.today = Day(10, 2, 2_027)
        let days = Period(.year, containing: scenario.today).days.filter(\.weekday.isWorkingDay)
        scenario.addWork(lasting: at(7), on: days.prefix(200))
        for day in days.prefix(150) {
            scenario.add("Train", on: day, 0..<at(1), in: Scenario.commute)
        }
        let hours = scenario.row(.year, beside: .hours(.year)).hours
        #expect(hours.text == "1,400" && hours.withCommute == "1,550 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-fhtg] over midnight each week has its part`() {
        let sunday = monday.advanced(by: -1)
        scenario.add("Train", on: sunday, at(23, 30)..<at(24, 30), in: Scenario.commute)
        addWork(at(8)..<at(12))
        #expect(hours().withCommute == "4.5 with commute")
        let last = scenario.week(of: sunday, beside: .hours(.week)).hours
        #expect(last.withCommute == "0.5 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-zd4t] a week that is off has none`() {
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        scenario.addCommute(on: scenario.today)
        #expect(hours().text == "Off" && hours().withCommute == nil)
        #expect(hours().spoken == "This week, 12 to 18 October: off")
        // With an hour of work it is not off as a whole.
        addWork(at(8)..<at(9))
        #expect(hours().withCommute == "1.8 with commute")
    }

    @Test(arguments: zip([.month, .year] as [Period.Unit], ["October", "2026"]))
    mutating func `a month or a year that is off has none`(unit: Period.Unit, name: String) {
        scenario.addAllDay("Hiking", on: Period(unit, containing: monday).days)
        scenario.addCommute(on: monday)
        let hours = scenario.row(unit, beside: .hours(unit)).hours
        #expect(hours.isOpen && hours.text == "Off" && hours.withCommute == nil)
        #expect(hours.spoken == "\(name): off")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-knxf] a missing vacation calendar changes nothing of it`() {
        addWork(at(8)..<at(12))
        addWays(at(7)..<at(8))
        scenario.removeCalendar(Scenario.vacation)
        #expect(hours().text == "4" && hours().withCommute == "5 with commute")
    }

    @Test
    mutating func `[SR-ffd7e36d99bb/AK-rsjr] one of two commute calendars is not enough`() {
        addWork(at(8)..<at(12))
        addWays(at(7)..<at(8))
        scenario.calendars.append("Car")
        scenario.assign(.commute, to: "Car")
        #expect(hours().withCommute == "5 with commute")
        scenario.removeCalendar("Car")
        #expect(hours().text == "4" && hours().withCommute == nil)
        #expect(hours().spoken == "This week, 12 to 18 October: actual 4 hours")
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-pp5s] without a commute calendar there is none`() {
        addWork(at(8)..<at(12))
        addWays(at(7)..<at(8))
        scenario.assign(nil, to: Scenario.commute)
        #expect(hours().text == "4" && hours().withCommute == nil)
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-t0kr] it is rounded from its own exact value`() {
        addWork(at(8)..<at(12))
        addWays(at(7, 57)..<at(8))
        #expect(hours().text == "4" && hours().withCommute == "4.1 with commute")
    }

    @Test
    mutating func `[SR-c7b9b036cd57/AK-r165] VoiceOver says it behind the actual hours`() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(monday...monday.advanced(by: 4))
        // Three ways of 45 minutes and one of 135.
        scenario.add("Train", on: monday, at(18)..<at(20, 15), in: Scenario.commute)
        let week = "This week, 12 to 18 October: actual 37.5 hours, "
        let spoken = scenario.elements(.hours(.week)).map(\.spoken)
        #expect(spoken.contains(week + "with the commute 42 hours, target 36 hours"))
        #expect(scenario.elements().map(\.spoken).contains(week + "target 36 hours"))
        let month = scenario.elements(.hours(.month)).map(\.spoken).first { $0.hasPrefix("Oct") }
        let words = "October: actual 37.5 hours, with the commute 42 hours, target 158.4 hours, "
        #expect(month == words + "target up to today 72 hours")
    }

    @Test
    mutating func `it is written as the device does, and only the large widget has it`() throws {
        addWork(at(8)..<at(12))
        addWays(at(6, 30)..<at(8))
        let week = scenario.week(.german, beside: .hours(.week))
        #expect(week.hours.withCommute == "5,5 with commute")
        for form in WidgetPage.Form.allCases {
            #expect(try scenario.widget(form).rows.allSatisfy { $0.hours.withCommute == nil })
        }
        #expect(try scenario.widget(.large).glass?.hours.withCommute == "5.5 with commute")
    }

    @Test(arguments: Period.Unit.allCases)
    mutating func `it is there from the first moment to the last one of the way`(
        unit: Period.Unit
    ) {
        addWays(at(7)..<at(8))
        var screen = Screen.on(scenario.today, scenario.settings)
        let figures = { [scenario] (screen: Screen, time: Date) in
            let page = scenario.home(on: screen, at: time).figures
            let hours = [page?.week.hours, page?.month.hours, page?.year.hours]
            return hours.compactMap(\.self).filter { $0.withCommute != nil }
        }
        #expect(figures(screen, start).isEmpty)
        screen.take(.tap(.hours(unit)), at: start)
        #expect(figures(screen, start).map(\.withCommute) == ["1 with commute"])
        #expect(figures(screen, start).first?.spoken.contains("commute") == true)
        let open = screen.restsFrom(at: start)
        screen.take(.tap(.hours(unit)), at: open)
        let rest = screen.restsFrom(at: open)
        #expect(rest > open && figures(screen, open).map(\.withCommute) == ["1 with commute"])
        // VoiceOver tells only of what is open, not of what is still seen while it closes.
        #expect(figures(screen, open).first?.spoken.contains("commute") == false)
        #expect(figures(screen, rest).isEmpty)
    }
}

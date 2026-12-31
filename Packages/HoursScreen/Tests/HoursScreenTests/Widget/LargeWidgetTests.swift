import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The weeks of the large widget, on its glass and in its list.
struct LargeWidgetTests {
    private var scenario = Scenario()
    /// The week before the present one.
    private let monday = Day(5, 10, 2_026)

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Day(14, 9, 2_026)...Day(18, 10, 2_026))
    }

    /// Takes the days of a week off and removes its work.
    private mutating func takeOff(_ days: ClosedRange<Day>, _ title: String = "Hiking") {
        let time = scenario.clock.interval(of: days)
        scenario.events.removeAll { event in
            if case .timed(let hours) = event.time { hours.intersects(time) } else { false }
        }
        scenario.addAllDay(title, on: days)
    }

    /// Adds a holiday on which no work has to be done.
    private mutating func addHoliday(on day: Day) {
        scenario.select("Epiphany", in: .holidays)
        scenario.addAllDay("Epiphany", on: day...day, in: Scenario.holidays)
    }

    /// Returns for how many hours the line of each week has room, as its days and its target say.
    private func scale() throws -> [Double] {
        try scenario.widget(.large).weeks
            .compactMap { week in
                guard let line = week.line, let target = line.target else { return nil }
                let hours = (week.hours.actualNumber ?? 0) / line.filled
                let sameHours = (week.hours.targetNumber ?? 0) / target
                return abs(hours - sameHours) < 1e-9 ? (hours * 100).rounded() / 100 : nil
            }
    }

    @Test
    func `only the two large widgets have a glass and show weeks`() throws {
        for form in WidgetPage.Form.allCases {
            let widget = try scenario.widget(form)
            let earlier = [WidgetPage.Form.large: 4, .sevenWeeks: 6][form]
            #expect((widget.glass != nil) == (earlier != nil))
            #expect(widget.weeks.count == (earlier.map { $0 + 1 } ?? 0))
            #expect(form.listedWeeks == earlier ?? 0)
        }
        #expect(try scenario.widget(.large).rows.map(\.id) == [.month, .year])
    }

    @Test
    func `a week keeps its number wherever it stands`() throws {
        let present = Weeks.number(of: scenario.today)
        let places: [WidgetPage.Week.Place] = [.glass, .row(0), .row(1), .row(2), .row(3)]
        let atRest = try scenario.widget(.large).weeks
        #expect(atRest.map(\.place) == places)
        #expect(atRest.map(\.id) == (0...4).map { present - $0 })
        #expect(atRest.map(\.isNow) == [true, false, false, false, false])
        let chosen = try scenario.widget(tapping: ["28 Sep": at(12)]).weeks
        #expect(chosen.map(\.place) == places)
        #expect(chosen.map(\.id) == [present - 2, present - 3, present - 4, present - 5, present])
        #expect(chosen.map(\.label) == ["28 Sep", "21 Sep", "14 Sep", "7 Sep", "Now"])
    }

    @Test
    func `the glass says what the app says of the same week when it is open`() throws {
        let widgets = [
            scenario.today: try scenario.widget(.large),
            monday: try scenario.widget(tapping: ["5 Oct": at(12)]),
        ]
        for (day, widget) in widgets {
            let page = scenario.week(of: day, beside: .hours(.week))
            let glass = try #require(widget.glass)
            #expect(glass.name == page.name && glass.subtitle == page.name.dates)
            #expect(glass.hours == page.hours && glass.onSite?.rate == page.onSite?.rate)
            #expect(glass.difference == page.difference.content?.text)
            #expect(glass.rateTitle == page.rateTitle && glass.difference == "+1.5")
        }
    }

    @Test
    mutating func `the same hours are equally long in all weeks`() throws {
        #expect(try scale() == [44, 44, 44, 44, 44])
        // A week of 50 hours needs more room, and all others get as much.
        scenario.add("Focus", on: monday, at(18)..<at(30, 30))
        #expect(try scale() == [50, 50, 50, 50, 50])
        #expect(try scenario.widget(.large).list.first?.line?.filled == 1)
        // So does one on the glass.
        scenario.events.removeAll { $0.title == EventTitle("Focus") }
        scenario.add("Focus", on: scenario.today, at(18)..<at(30, 30))
        #expect(try scale() == [50, 50, 50, 50, 50])
        #expect(try scenario.widget(.large).weeks.first?.line?.filled == 1)
        // So does a target.
        try scenario.setTarget(60)
        #expect(try scale() == [60, 60, 60, 60, 60])
        #expect(try scenario.widget(.large).weeks.allSatisfy { $0.line?.target == 1 })
    }

    @Test
    func `a day has its hours as in the app, and only today has a mark`() throws {
        let weeks = try scenario.widget(tapping: ["5 Oct": at(12)]).weeks
        for week in weeks {
            let blocks = try #require(week.line).blocks
            #expect(blocks.map(\.hours) == ["8.5", "7.5", "8", "7.25", "6.25"])
            #expect(blocks.filter(\.isToday).map(\.id) == (week.isNow ? [scenario.today] : []))
        }
    }

    @Test
    mutating func `a week that is off as a whole has its reasons in the place of its days`() throws
    {
        takeOff(monday...monday.advanced(by: 3))
        takeOff(monday.advanced(by: 4)...monday.advanced(by: 4), "Moving")
        let row = try #require(try scenario.widget(.large).list.first)
        #expect(row.reasons == ["Hiking, Moving", "Hiking +1"] && row.line == nil)
        #expect(row.hours.text == "Off")
        #expect(row.spoken == "Week 41, 5 to 11 October: off, Hiking, Moving")
        let widget = try scenario.widget(tapping: ["5 Oct": at(12)])
        #expect(widget.weeks.first?.reasons == row.reasons && widget.glass?.reasons == row.reasons)
        #expect(widget.glass?.hours.text == "Off" && widget.glass?.difference == nil)
        #expect(
            widget.spoken == """
                Week 41, 5 to 11 October: off, 100 percent on site. \
                Monday, Tuesday, Wednesday and Thursday: Vacation, Hiking. \
                Friday: Vacation, Moving
                """
        )
    }

    @Test
    mutating func `a reason on both sides of another one is named once`() throws {
        takeOff(monday...monday.advanced(by: 6))
        addHoliday(on: monday.advanced(by: 2))
        let row = try #require(try scenario.widget(.large).list.first)
        #expect(row.reasons == ["Hiking, Epiphany", "Hiking +1"])
        let widget = try scenario.widget(tapping: ["5 Oct": at(12)])
        #expect(
            widget.spoken.hasSuffix(
                """
                Monday, Tuesday, Thursday and Friday: Vacation, Hiking. \
                Wednesday: Holiday, Epiphany
                """
            )
        )
    }

    @Test
    mutating func `days without a title and with the name of their calendar have one reason`()
        throws
    {
        takeOff(monday...monday.advanced(by: 1), "")
        takeOff(monday.advanced(by: 2)...monday.advanced(by: 4), "Vacation")
        #expect(try scenario.widget(.large).list.first?.reasons == ["Vacation"])
    }

    @Test
    mutating func `a week with a day of work has its hours, and its reason only on the glass`()
        throws
    {
        takeOff(monday...monday)
        let row = try #require(try scenario.widget(.large).list.first)
        #expect(row.reasons.isEmpty && row.hours.text == "29" && row.line?.blocks.count == 4)
        let glass = try scenario.widget(tapping: ["5 Oct": at(12)]).glass
        #expect(glass?.reasons == ["Hiking"])
    }

    @Test
    mutating func `a missing commute calendar leaves the reasons`() throws {
        takeOff(monday...monday.advanced(by: 4))
        scenario.removeCalendar(Scenario.commute)
        #expect(try scenario.widget(.large).list.first?.reasons == ["Hiking"])
        let widget = try scenario.widget(tapping: ["5 Oct": at(12)])
        #expect(widget.weeks.first?.reasons == ["Hiking"])
        #expect(widget.spoken.hasSuffix("Vacation, Hiking. Commute calendar missing: Commute"))
    }

    @Test
    mutating func `a missing vacation calendar leaves the hours of all weeks`() throws {
        // The reasons may be incomplete now, so not even a holiday stands there.
        addHoliday(on: scenario.today)
        scenario.removeCalendar(Scenario.vacation)
        let widget = try scenario.widget(.large)
        #expect(widget.note?.text == "Vacation calendar missing")
        #expect(widget.glass?.hours.withCommute == "39.8 with commute")
        #expect(widget.glass?.hours.behindActual == "h" && widget.glass?.difference == nil)
        #expect(widget.glass?.rateTitle == nil && widget.glass?.reasons.isEmpty == true)
        #expect(widget.weeks.allSatisfy { $0.hours.text == "37.5" && $0.reasons.isEmpty })
        #expect(widget.weeks.map(\.line?.blocks.count) == Array(repeating: 5, count: 5))
        #expect(widget.weeks.allSatisfy { $0.line?.target == nil })
        #expect(widget.rows.allSatisfy { $0.line == nil })
    }

    @Test
    func `a week without any event says so, and the list keeps its line for the target`() throws {
        let widget = try scenario.widget(tapping: ["14 Sep": at(12), "7 Sep": at(12, 1)])
        #expect(widget.glass?.nothing == "Nothing recorded")
        #expect(widget.glass?.hours.isZero == true && widget.weeks.first?.line?.filled == 0)
        #expect(widget.weeks.first?.line?.target != nil)
        #expect(
            widget.spoken == """
                Week 37, 7 to 13 September: actual 0 hours, target 36 hours, no recorded days
                """
        )
    }

    @Test
    func `before the first reading there are names and the dates of the weeks`() throws {
        let schedule = WidgetSchedule(readingAt: scenario.time, clock: scenario.clock, listing: 4)
        let entry = try #require(schedule.entries.first)
        let widget = WidgetPage(.large, at: entry, scenario.unread, .british)
        #expect(widget.glass?.name.title == "This week" && widget.glass?.subtitle == "12 – 18 Oct")
        #expect(widget.glass?.hours.text == nil && widget.glass?.rateTitle == "On site")
        #expect(widget.glass?.nothing == nil && widget.glass?.difference == nil)
        #expect(widget.weeks.map(\.label) == ["Now", "5 Oct", "28 Sep", "21 Sep", "14 Sep"])
        #expect(widget.weeks.allSatisfy { $0.line == nil && $0.hours.text == nil })
        #expect(widget.weeks.flatMap(\.reasons).isEmpty)
        #expect(widget.rows.map(\.spoken) == ["October", "2026"])
        #expect(widget.spoken == "This week, 12 to 18 October")
    }

    @Test
    func `old figures tell their age last`() throws {
        let seen = scenario.time(on: scenario.today, at(17))
        let widget = try scenario.widget(.large, seen: seen)
        #expect(widget.spoken.hasSuffix("Friday 6.25 hours. As of 12:00"))
        #expect(widget.glass?.name.dates == "12 – 18 Oct" && widget.age?.text == "As of 12:00")
    }
}

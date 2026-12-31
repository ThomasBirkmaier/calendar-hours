import HoursCore
import Testing

@testable import HoursScreen

/// What a widget shows long after it has read the calendars.
struct WidgetTimeTests {
    private var scenario = Scenario()
    private let january2027 = Month(1, of: 2_027)

    @Test
    mutating func `[SR-d8ac060163a0/AK-pc0r] on a Monday the hours of the new week`() throws {
        let (sunday, monday) = (Day(17, 1, 2_027), Day(18, 1, 2_027))
        scenario.today = sunday
        scenario.add("Project", on: Day(15, 1, 2_027), at(9)..<at(17))
        scenario.add("Project", on: monday, at(9)..<at(12))
        let seen = scenario.time(on: monday, at(8))
        for form in [WidgetPage.Form.small, .medium, .lockScreen] {
            let before = try #require(try scenario.widget(form).rows.first)
            #expect(before.name.dates == "11 – 17 Jan" && before.hours.actual == .known("8"))
            let after = try #require(try scenario.widget(form, seen: seen).rows.first)
            #expect(after.name.title == "This week" && after.name.dates == "18 – 24 Jan")
            #expect(after.hours.actual == .known("3"))
        }
    }

    @Test
    mutating func `[SR-d8ac060163a0/AK-j083] the list of the large widget goes on with the week`()
        throws
    {
        let monday = Day(18, 1, 2_027)
        scenario.today = Day(13, 1, 2_027)
        scenario.addWork(from: Day(11, 1, 2_027), 37, 30)
        scenario.addWork(from: monday, 3)
        let widget = try scenario.widget(.large, seen: scenario.time(on: monday, at(8)))
        #expect(widget.glass?.name.title == "This week" && widget.glass?.hours.text == "3")
        #expect(widget.glass?.name.dates == "18 – 24 Jan")
        #expect(widget.list.map(\.label) == ["11 Jan", "4 Jan", "28 Dec", "21 Dec"])
        #expect(widget.list.first?.hours.text == "37.5")
    }

    @Test
    mutating func `[SR-d8ac060163a0/AK-q2q4] the columns go on with the week`() throws {
        let monday = Day(18, 1, 2_027)
        scenario.today = Day(13, 1, 2_027)
        scenario.addWork(from: Day(11, 1, 2_027), 37, 30)
        #expect(try scenario.widget(.sevenWeeks).weeks.last?.hours.text == "37.5")
        let weeks = try scenario.widget(.sevenWeeks, seen: scenario.time(on: monday, at(8))).weeks
        #expect(weeks.map(\.label) == ["W50", "W51", "W52", "W53", "W1", "W2", "Now"])
        #expect(weeks.map(\.hours.text).suffix(2) == ["37.5", "0"])
        #expect(weeks.last?.spoken.hasPrefix("This week, 18 to 24 January") == true)
    }

    @Test
    mutating func `[SR-d8ac060163a0/AK-v0y3] in February no rate of January`() throws {
        scenario.today = january2027.days.upperBound
        scenario.addOrdinaryDays(january2027.days)
        #expect(try scenario.widget(.medium).rows[1].onSite?.rate.percent.content != nil)
        let seen = scenario.time(on: Day(1, 2, 2_027), at(8))
        let month = try scenario.widget(.medium, seen: seen).rows[1]
        #expect(month.name.title == "February" && month.onSite?.rate.percent == .nothing)
    }

    @Test
    mutating func `[SR-d8ac060163a0/AK-szgy] on New Year's Day the hours of the new year`() throws {
        scenario.today = Day(31, 12, 2_027)
        scenario.add("Project", on: scenario.today, at(9)..<at(17))
        scenario.add("Project", on: Day(29, 12, 2_028), at(9)..<at(12))
        #expect(try scenario.widget(.medium).rows[2].hours.actual == .known("8"))
        let seen = scenario.time(on: Day(1, 1, 2_028), at(8))
        let year = try scenario.widget(.medium, seen: seen).rows[2]
        #expect(year.name.title == "2028" && year.hours.actual == .known("3"))
        #expect(year.onSite?.rate.spoken == "2028: 0 percent on site")
    }

    @Test(arguments: [WidgetPage.Form.small, .medium, .large, .sevenWeeks])
    func `[SR-cb242e3203aa/AK-gmn7] [SR-cb242e3203aa/AK-k549] old figures tell their time`(
        form: WidgetPage.Form
    ) throws {
        let read = scenario.time(on: scenario.today, at(14, 20))
        func age(at minutes: Int) throws -> String? {
            let seen = scenario.time(on: scenario.today, minutes)
            return try scenario.widget(form, read: read, seen: seen).age?.text
        }
        #expect(try age(at: at(17, 5)) == "As of 14:20")
        #expect(try age(at: at(15, 5)) == nil)
    }

    @Test(arguments: [WidgetPage.Form.large, .sevenWeeks])
    func `[SR-cb242e3203aa/AK-r8s9] [SR-cb242e3203aa/AK-km5b] in the place of the dates`(
        form: WidgetPage.Form
    ) throws {
        let read = scenario.time(on: scenario.today, at(14, 20))
        let subtitles = try [at(16, 19), at(17, 5)]
            .map { minutes in
                let seen = scenario.time(on: scenario.today, minutes)
                return try scenario.widget(form, read: read, seen: seen).glass?.subtitle
            }
        #expect(subtitles == ["12 – 18 Oct", "As of 14:20"])
    }

    @Test(arguments: [WidgetPage.Form.small, .month])
    mutating func `[SR-cb242e3203aa/AK-tqkq] a cause takes the place of the age`(
        form: WidgetPage.Form
    ) throws {
        scenario.removeCalendar(Scenario.vacation)
        let read = scenario.time(on: scenario.today, at(14, 20))
        let seen = scenario.time(on: scenario.today, at(17, 5))
        let small = try scenario.widget(form, read: read, seen: seen)
        #expect(small.note?.short == "Calendar missing" && small.age == nil)
        #expect(small.spoken.hasSuffix("Vacation calendar missing: Vacation"))
        for roomy in [WidgetPage.Form.medium, .large, .sevenWeeks] {
            #expect(try scenario.widget(roomy, read: read, seen: seen).age?.text == "As of 14:20")
        }
    }
}

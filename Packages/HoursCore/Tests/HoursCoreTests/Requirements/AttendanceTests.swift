import HoursCore
import Testing

@Suite("Show the attendance rate and recognise days on site")
struct AttendanceTests {
    private var scenario = Scenario()

    private var week: ReportText {
        scenario.shows(.week, of: .monday)
    }

    init() {
        scenario.rules.commuteTitles = [EventTitle("Commute")]
        scenario.rules.sickTitles = [EventTitle("Sick")]
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-g2bm] two of five days on site are 40 percent`() {
        scenario.addWork(on: .wednesday ... .friday)
        commute(on: .monday, .tuesday)
        #expect(week.attendance == "40")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-z5w2] days without an event do not count`() {
        scenario.addWork(on: .tuesday ... .wednesday)
        commute(on: .monday)
        #expect(week.attendance == "33")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-qgz5] a Saturday does not count`() {
        scenario.addWork(on: [.tuesday, .saturday])
        commute(on: .monday)
        #expect(week.attendance == "50")
    }

    @Test
    func `[SR-34259204ccc7/AK-jmd0] a week without a recorded day has no rate`() {
        #expect(week.attendance == nil)
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-d59c] a month counts its days`() {
        let days = Month.february2027.days.filter(\.weekday.isWorkingDay)
        scenario.addWork(on: days)
        for day in days.prefix(5) { commute(on: day) }
        #expect(days.count == 20)
        #expect(scenario.shows(.month, of: .init(1, in: .february2027)).attendance == "25")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-hjny] a year counts its days`() {
        let days = Period.year(2_027).days.filter(\.weekday.isWorkingDay).prefix(220)
        scenario.addWork(on: days)
        for day in days.prefix(110) { commute(on: day) }
        #expect(scenario.shows(.year, of: .monday).attendance == "50")
    }

    @Test
    mutating func `half a percent rounds up`() {
        scenario.addWork(on: Month.february2027.days.filter(\.weekday.isWorkingDay).prefix(8))
        commute(on: .init(1, in: .february2027))
        #expect(scenario.shows(.month, of: .init(1, in: .february2027)).attendance == "13")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-fbmp] one commute makes a day on site`() {
        scenario.addWork(on: .monday ... .friday)
        commute(on: .monday)
        #expect(week.attendance == "20")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-tpx4] two commutes on a day count once`() {
        scenario.addWork(on: .monday ... .friday)
        commute(on: .monday, .monday)
        #expect(week.attendance == "20")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-y0g6] a week without a commute has 0 percent`() {
        scenario.addWork(on: .monday ... .friday)
        #expect(week.attendance == "0")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-vpk9] a day off counts as on site`() {
        scenario.addWork(on: .thursday ... .friday)
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        commute(on: .monday, .tuesday)
        #expect(week.attendance == "60")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-j64z] a week of days off has 100 percent`() {
        scenario.addAllDay("Away", on: .monday ... .friday)
        #expect(week.attendance == "100")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-cqty] a sick day counts as on site`() {
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addWork(on: .tuesday ... .friday)
        #expect(week.attendance == "20")
    }

    private mutating func commute(on days: Day...) {
        for day in days {
            scenario.add("Commute", on: day, at(7)..<at(8))
        }
    }
}

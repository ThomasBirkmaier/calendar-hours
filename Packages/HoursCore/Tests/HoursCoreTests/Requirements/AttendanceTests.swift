import HoursCore
import Testing

@Suite("Show the attendance rate and recognise days on site")
struct AttendanceTests {
    private var scenario = Scenario()

    private var week: ShownFigures {
        get throws { try scenario.shows(.week, of: .monday) }
    }

    init() {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.select("Sick", in: .sickness)
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-g2bm] two of five days on site are 40 percent`() throws {
        scenario.addWork(on: .wednesday ... .friday)
        commute(on: .monday, .tuesday)
        #expect(try week.attendance == "40")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-z5w2] days without an event do not count`() throws {
        scenario.addWork(on: .tuesday ... .wednesday)
        commute(on: .monday)
        #expect(try week.attendance == "33")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-qgz5] a Saturday does not count`() throws {
        scenario.addWork(on: [.tuesday, .saturday])
        commute(on: .monday)
        #expect(try week.attendance == "50")
    }

    @Test
    func `[SR-34259204ccc7/AK-jmd0] a week without a recorded day has no rate`() throws {
        #expect(try week.attendance == nil)
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-d59c] a month counts its days`() throws {
        let days = Month.february2027.days.filter(\.weekday.isWorkingDay)
        scenario.addWork(on: days)
        scenario.addCommute(on: days.prefix(5))
        #expect(days.count == 20)
        #expect(try scenario.shows(.month, of: .init(1, in: .february2027)).attendance == "25")
    }

    @Test
    mutating func `[SR-34259204ccc7/AK-hjny] a year counts its days`() throws {
        let days = Period(.year, containing: .monday).days.filter(\.weekday.isWorkingDay)
            .prefix(220)
        scenario.addWork(on: days)
        scenario.addCommute(on: days.prefix(110))
        #expect(try scenario.shows(.year, of: .monday).attendance == "50")
    }

    @Test
    mutating func `[SR-3e2691f96f24/AK-zmh6] half a percent rounds up`() throws {
        scenario.addWork(on: Month.february2027.days.filter(\.weekday.isWorkingDay).prefix(8))
        commute(on: .init(1, in: .february2027))
        #expect(try scenario.shows(.month, of: .init(1, in: .february2027)).attendance == "13")
    }

    @Test
    mutating func `[SR-3e2691f96f24/AK-pzfn] two thirds are 67 percent`() throws {
        let days = Month.january2027.days.filter(\.weekday.isWorkingDay)
        scenario.addWork(on: days)
        scenario.addCommute(on: days.prefix(14))
        #expect(try scenario.shows(.month, of: .monday).attendance == "67")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-fbmp] one commute makes a day on site`() throws {
        scenario.addWork(on: .monday ... .friday)
        commute(on: .monday)
        #expect(try week.attendance == "20")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-tpx4] two commutes on a day count once`() throws {
        scenario.addWork(on: .monday ... .friday)
        commute(on: .monday, .monday)
        #expect(try week.attendance == "20")
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-y0g6] a week without a commute has 0 percent`() throws {
        scenario.addWork(on: .monday ... .friday)
        #expect(try week.attendance == "0")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-vpk9] a day off counts as on site`() throws {
        scenario.addWork(on: .thursday ... .friday)
        scenario.addAllDay("Away", on: .wednesday ... .wednesday)
        commute(on: .monday, .tuesday)
        #expect(try week.attendance == "60")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-j64z] a week of days off has 100 percent`() throws {
        scenario.addAllDay("Away", on: .monday ... .friday)
        #expect(try week.attendance == "100")
    }

    @Test
    mutating func `[SR-ea75e3b55960/AK-cqty] a sick day counts as on site`() throws {
        scenario.addAllDay("Sick", on: .monday ... .monday, in: Scenario.work)
        scenario.addWork(on: .tuesday ... .friday)
        #expect(try week.attendance == "20")
    }

    private mutating func commute(on days: Day...) {
        scenario.addCommute(on: days)
    }

    @Test
    mutating func `[SR-35dc69d63569/AK-n7p4] a commute on a Saturday is no day on site`() throws {
        scenario.addWork(on: .monday ... .friday)
        commute(on: Day.friday.advanced(by: 1))
        #expect(try week.attendance == "0")
    }
}

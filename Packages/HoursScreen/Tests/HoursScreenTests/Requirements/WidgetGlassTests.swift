import HoursCore
import Testing

@testable import HoursScreen

/// The week on the glass of the large widget, and its days on site.
struct WidgetGlassTests {
    private var scenario = Scenario()
    private let monday = Day(11, 1, 2_027)

    private var days: ClosedRange<Day> { monday...monday.advanced(by: 4) }

    init() {
        scenario.today = Day(13, 1, 2_027)
    }

    /// What stands on the glass of the large widget.
    private func glass() throws -> WidgetPage.Glass {
        try #require(try scenario.widget(.large).glass)
    }

    /// The days on the glass.
    private func blocks() throws -> [WeekLine.Block] {
        try #require(try scenario.widget(.large).weeks.first?.line).blocks
    }

    @Test
    mutating func `[SR-2f176a635318/AK-b41d] the current week with its difference`() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(days)
        let glass = try glass()
        #expect(glass.name.title == "This week" && glass.subtitle == "11 – 17 Jan")
        #expect(glass.hours.actual == .known("37.5") && glass.hours.target == .known("36"))
        #expect(glass.hours.behindActual == "/ 36" && glass.difference == "+1.5")
        #expect(glass.reasons.isEmpty && glass.nothing == nil)
    }

    @Test
    mutating func `[SR-2f176a635318/AK-rphc] each day has its hours, and today has a mark`() throws
    {
        scenario.addWeek(from: monday, [at(8, 30), at(7, 30), at(8), at(7), at(6, 30)])
        let blocks = try blocks()
        #expect(blocks.map(\.letter) == ["M", "T", "W", "T", "F"])
        #expect(blocks.map(\.hours) == ["8.5", "7.5", "8", "7", "6.5"])
        #expect(blocks.map(\.isToday) == [false, false, true, false, false])
    }

    @Test
    mutating func `[SR-2f176a635318/AK-hjf3] without a target there is no difference`() throws {
        scenario.addWork(from: monday, 22, 30)
        let glass = try glass()
        #expect(glass.hours.actual == .known("22.5") && glass.hours.target == .nothing)
        #expect(glass.hours.behindActual == "h" && glass.difference == nil)
    }

    @Test
    mutating func `[SR-2f176a635318/AK-j6bw] a week without an event`() throws {
        try scenario.setTarget(36)
        let glass = try glass()
        #expect(glass.hours.actual == .known("0") && glass.hours.isZero)
        #expect(glass.hours.target == .known("36") && glass.difference == nil)
        #expect(glass.nothing == "Nothing recorded")
        #expect(try blocks().isEmpty)
    }

    @Test
    mutating func `[SR-2f176a635318/AK-vn3y] the reason of a day off`() throws {
        scenario.addOrdinaryDays(monday...monday.advanced(by: 3))
        scenario.addAllDay("Hiking", on: Day(15, 1, 2_027)...Day(15, 1, 2_027))
        #expect(try glass().reasons == ["Hiking"])
        #expect(try glass().nothing == nil)
    }

    @Test
    mutating func `[SR-2f176a635318/AK-n8k5] of many reasons the first ones and how many more`()
        throws
    {
        for (day, title) in zip(days, ["Hiking", "Sailing", "Moving", "Skiing", "Chess"]) {
            scenario.addAllDay(title, on: day...day)
        }
        #expect(
            try glass().reasons == [
                "Hiking, Sailing, Moving, Skiing, Chess", "Hiking, Sailing, Moving, Skiing +1",
                "Hiking, Sailing, Moving +2", "Hiking, Sailing +3", "Hiking +4",
            ]
        )
    }

    @Test
    mutating func `[SR-2f176a635318/AK-zf9j] the rate and the time with the commute`() throws {
        scenario.addOrdinaryDays(days)
        // Three ways of 45 minutes and one of 135.
        scenario.add(
            "Train",
            on: days.upperBound.advanced(by: -1),
            at(18)..<at(20, 15),
            in: Scenario.commute,
        )
        let glass = try glass()
        #expect(glass.hours.actual == .known("37.5"))
        #expect(glass.hours.withCommute == "42 with commute")
        #expect(glass.rateTitle == "On site" && glass.onSite?.rate.percent == .known("60%"))
    }

    @Test
    mutating func `[SR-2f176a635318/AK-vggm] without a commute no time with it`() throws {
        scenario.addWeek(from: monday, [at(8), at(8)])
        let glass = try glass()
        #expect(glass.hours.actual == .known("16") && glass.hours.withCommute == nil)
        #expect(glass.onSite?.rate.percent == .known("0%"))
    }

    @Test
    mutating func `[SR-2f176a635318/AK-qjpw] without days on site nothing tells of them`() throws {
        scenario.addOrdinaryDays(Day(14, 12, 2_026)...days.upperBound)
        #expect(try scenario.widget(.large).spoken.contains("on site"))
        scenario.assign(nil, to: Scenario.commute)
        let widget = try scenario.widget(.large)
        let glass = try #require(widget.glass)
        #expect(glass.onSite == nil && glass.rateTitle == nil && glass.hours.withCommute == nil)
        #expect(widget.rows.count == 2 && widget.rows.allSatisfy { $0.onSite == nil })
        let blocks = widget.weeks.compactMap(\.line).flatMap(\.blocks)
        #expect(blocks.count == 25 && blocks.allSatisfy(\.isFilled))
        let telling = texts(in: widget)
            .filter { text in ["site", "commute"].contains(where: text.lowercased().contains) }
        #expect(telling.isEmpty)
    }
}

import HoursCore
import Testing

@testable import HoursScreen

/// The month and the year that the home screen shows beside a week.
struct HomePagePeriodTests {
    private var scenario = Scenario()

    /// Returns the names of the periods on the home screen, the week by its dates, once the person
    /// has done some steps.
    private func names(after steps: Step...) -> [String?] {
        let page = scenario.home(after: steps).figures
        return [page?.week.name.dates, page?.month.name.title, page?.year.name.title]
    }

    private func visit(_ day: Day) -> Step { .visit(week: Weeks.number(of: day)) }

    @Test
    func `[SR-61dedd443d7a/AK-qh9c] a week shows the month of its Thursday`() {
        #expect(names(after: visit(Day(26, 4, 2_027))) == ["26 Apr – 2 May", "April", "2027"])
    }

    @Test
    func `[SR-61dedd443d7a/AK-zvvg] the next week shows the next month`() {
        let names = names(after: visit(Day(26, 4, 2_027)), .move(1))
        #expect(names == ["3 – 9 May", "May", "2027"])
    }

    @Test
    func `[SR-61dedd443d7a/AK-tq4m] a week that starts in the month before`() {
        #expect(names(after: visit(Day(29, 3, 2_027))) == ["29 Mar – 4 Apr", "April", "2027"])
    }

    @Test
    mutating func `[SR-61dedd443d7a/AK-xfrb] New Year's Day shows its own month and year`() {
        scenario.today = Day(1, 1, 2_027)
        #expect(names() == ["28 Dec – 3 Jan", "January", "2027"])
    }

    @Test
    mutating func `[SR-61dedd443d7a/AK-nrcb] the days before it show the old year`() {
        scenario.today = Day(30, 12, 2_026)
        #expect(names() == ["28 Dec – 3 Jan", "December", "2026"])
    }

    @Test
    func `[SR-61dedd443d7a/AK-zbyt] a week whose Thursday lies in the new year`() {
        #expect(names(after: visit(Day(29, 12, 2_025))) == ["29 Dec – 4 Jan", "January", "2026"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-mn9k] one month back selects its first week`() {
        let names = names(after: visit(Day(13, 1, 2_027)), .tap(.hours(.month)), .move(-1))
        #expect(names == ["30 Nov – 6 Dec", "December", "2026"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-c7v2] one year forward selects its first week`() {
        let names = names(after: visit(Day(13, 1, 2_027)), .tap(.hours(.year)), .move(1))
        #expect(names == ["3 – 9 Jan", "January", "2028"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-q5x7] one month forward to the month of today selects this week`() {
        let names = names(after: visit(Day(16, 9, 2_026)), .tap(.hours(.month)), .move(1))
        #expect(names == ["12 – 18 Oct", "October", "2026"])
    }

    @Test
    func `[SR-52ce13288a6a/AK-vq9p] one year back to the year of today selects this week`() {
        let names = names(after: visit(Day(13, 1, 2_027)), .tap(.hours(.year)), .move(-1))
        #expect(names == ["12 – 18 Oct", "October", "2026"])
    }

    @Test
    mutating func `a day that is chosen in a week changes neither month nor year`() {
        let newYear = Step.day(Day(1, 1, 2_027))
        #expect(names(after: newYear) == ["28 Dec – 3 Jan", "December", "2026"])
        let names = names(after: newYear, .tap(.hours(.month)))
        #expect(names == ["28 Dec – 3 Jan", "December", "2026"])
        scenario.today = Day(1, 1, 2_027)
        #expect(
            self.names(after: .day(Day(29, 12, 2_026))) == ["28 Dec – 3 Jan", "January", "2027"]
        )
    }

    @Test
    func `an open year stays in a week that it shares with another one`() {
        let week = visit(Day(1, 1, 2_027))
        let names = names(after: visit(Day(13, 1, 2_027)), .tap(.hours(.year)), week)
        #expect(names == ["28 Dec – 3 Jan", "January", "2027"])
    }

    @Test
    mutating func `[SR-61dedd443d7a/AK-vcpf] an open year stays in the week of today`() {
        scenario.today = Day(30, 12, 2_026)
        let week = visit(scenario.today)
        let names = names(after: visit(Day(13, 1, 2_027)), .tap(.hours(.year)), week)
        #expect(names == ["28 Dec – 3 Jan", "January", "2027"])
    }

    @Test
    mutating func `[SR-61dedd443d7a/AK-xkqx] the next month is on show in a week it shares`() {
        scenario.today = Day(30, 11, 2_026)
        let open = Step.tap(.hours(.month))
        #expect(names(after: open, .move(1)) == ["30 Nov – 6 Dec", "December", "2026"])
        // Once its hours are closed, the week shows the month of today.
        #expect(names(after: open, .move(1), .back) == ["30 Nov – 6 Dec", "November", "2026"])
    }

    @Test
    func `on the way to another week the figures tell of the one under the cursor`() {
        var screen = Screen.on(scenario.today)
        screen.take(visit(Day(26, 4, 2_027)), at: start)
        let page = scenario.home(on: screen, at: start).figures
        #expect(page?.week.name.title == "This week" && page?.month.name.title == "October")
        #expect(page?.today == nil)
    }
}

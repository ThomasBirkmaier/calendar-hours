import HoursCore
import Testing

@testable import HoursScreen

/// The week in a window: its days, its difference and what a click on its hours does.
struct WideWeekTests {
    private static let tuesday = Day(13, 10, 2_026)

    private var scenario = Scenario()

    init() { scenario.add("Focus", on: Self.tuesday, at(9)..<at(12)) }

    /// Returns whether the days are on show, with the only event on Tuesday.
    private func showsDays(in width: Double, after steps: Step...) -> Bool {
        let week = scenario.figures(in: width, after: steps)?.week
        let days = week?.days.content ?? []
        #expect(days.map(\.weekday) == ["Mon", "Tue", "Wed", "Thu", "Fri"])
        let row = days.first { $0.id == Self.tuesday }
        #expect(row?.hours == .known("3"))
        #expect(row?.spoken.hasSuffix("Focus from 09:00 to 12:00") == true)
        return week?.showsDays == true
    }

    @Test
    func `[SR-217b0933ea38/AK-pnn4] [SR-217b0933ea38/AK-kjtv] the days stand in a wide window`() {
        #expect(showsDays(in: 1_120) && showsDays(in: 756))
    }

    @Test
    func `[SR-217b0933ea38/AK-fj74] in a narrow one they open`() {
        #expect(!showsDays(in: 440))
        #expect(showsDays(in: 440, after: .tap(.hours(.week))))
        #expect(!showsDays(in: 440, after: .tap(.hours(.month))))
    }

    @Test
    func `[SR-217b0933ea38/AK-yzyy] [SR-217b0933ea38/AK-vmsb] they stay beside all else`() {
        #expect(showsDays(in: 1_120, after: .tap(.hours(.month))))
        #expect(showsDays(in: 1_120, after: .tap(.attendance(.week))))
        #expect(showsDays(in: 1_120, after: .tap(.settings(nil))))
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-zgh0] a day off says its reason there`() {
        let wednesday = scenario.today
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        let week = scenario.figures()?.week
        let row = week?.days.content?.first { $0.id == wednesday }
        #expect(row?.dayOff?.spoken == "Vacation, Hiking")
        // Each day says it itself, so the week does not say it once more.
        #expect(week?.note == nil && scenario.figures(in: 440)?.week.note != nil)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-jf4q] [SR-b572f767c010/AK-j4f2] the difference stands`()
        throws
    {
        try scenario.setTarget(40)
        scenario.addWork(lasting: at(17, 30), on: [Day(14, 10, 2_026), Day(15, 10, 2_026)])
        for steps in [[], [Step.tap(.hours(.month))], [.tap(.attendance(.year))]] {
            let page = scenario.figures(after: steps)
            #expect(page?.week.difference.content?.text == "\u{2212}2")
        }
        #expect(scenario.figures(in: 440)?.week.difference == .nothing)
    }

    @Test
    mutating func `[SR-b572f767c010/AK-g15g] an empty week has its reason in this place`() throws {
        try scenario.setTarget(40)
        let next = scenario.figures(after: [.move(1)])?.week
        #expect(next?.difference == .nothing && next?.hours.target == .known("40"))
        #expect(next?.note == .empty("Nothing planned yet"))
    }

    @Test
    func `the hours of the week are a button only while a click leads back to them`() {
        let rest = scenario.figures()
        #expect(rest?.week.hours.isButton == false && rest?.week.hours.isOpen == true)
        #expect(rest?.month.hours.isButton == true && rest?.year.hours.isButton == true)
        let settings = scenario.figures(after: [.tap(.settings(nil))])
        #expect(settings?.week.hours.isButton == false)
        for open in [Place.Open.hours(.month), .hours(.year), .attendance(.week), .remaining] {
            let hours = scenario.figures(after: [.tap(open)])?.week.hours
            #expect(hours?.isButton == true && hours?.isOpen == false)
            #expect(scenario.figures(after: [.tap(open), hours?.step]) == rest)
        }
        for steps in [[], [Step.tap(.hours(.week))]] {
            #expect(scenario.figures(in: 440, after: steps)?.week.hours.isButton == true)
        }
    }
}

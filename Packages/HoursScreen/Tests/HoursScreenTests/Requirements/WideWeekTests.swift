import Foundation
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
    func `the week says that its days are on show, beside all else where there is room`() {
        for open in [Place.Open.hours(.month), .attendance(.week)] {
            #expect(
                showsDays(in: 756, after: .tap(open)) && !showsDays(in: 440, after: .tap(open))
            )
        }
        #expect(showsDays(in: 1_120) && !showsDays(in: 440))
        #expect(showsDays(in: 440, after: .tap(.hours(.week))))
    }

    @Test
    mutating func `[SR-217b0933ea38/AK-mq8d] [SR-217b0933ea38/AK-wrs2] the settings`() throws {
        try scenario.setTarget(40)
        #expect(!showsDays(in: 756, after: .tap(.settings(nil))))
        #expect(showsDays(in: 1_120, after: .tap(.settings(nil))))
        // They are there until they have been pressed together, and as soon as they come back.
        var screen = scenario.window(756, after: [.tap(.settings(nil))])
        let week = { [scenario] (screen: Screen, time: Double) in
            scenario.home(on: screen, at: start + time).figures?.week
        }
        #expect(week(screen, 0.1)?.showsDays == true && week(screen, 9)?.showsDays == false)
        #expect(week(screen, 9)?.difference.content != nil)
        screen.take(.back, at: start + 9)
        #expect(week(screen, 9)?.showsDays == true)
    }

    @Test
    mutating func `a day off says its reason itself, so the week does not say it once more`() {
        let wednesday = scenario.today
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        let week = scenario.figures()?.week
        let row = week?.days.content?.first { $0.id == wednesday }
        #expect(row?.dayOff?.spoken == "Vacation, Hiking")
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
    mutating func `[SR-b572f767c010/AK-g15g] [SR-7f2993126831/AK-gc08] an empty week says so`()
        throws
    {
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

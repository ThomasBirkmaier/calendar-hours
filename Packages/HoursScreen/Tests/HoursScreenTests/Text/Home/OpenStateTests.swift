import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the figures of the home screen know what is open.
struct OpenStateTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()

    init() {
        scenario.setGoal(60)
        scenario.addOther("Training", 18..<20, on: scenario.today)
    }

    /// Returns whether the figures are open, by a word for each one.
    private func openFigures(_ page: HomeFigures) -> [String] {
        let figures = [
            ("hours of the week", page.week.hours.isOpen),
            ("hours of the month", page.month.hours.isOpen),
            ("hours of the year", page.year.hours.isOpen),
            ("rate of the week", page.week.onSite?.rate.isOpen == true),
            ("rate of the month", page.month.onSite?.rate.isOpen == true),
            ("rate of the year", page.year.onSite?.rate.isOpen == true),
            ("remaining days", page.month.onSite?.remaining?.isOpen == true),
            ("calendar", page.others?.all.first?.isOpen == true),
        ]
        return figures.filter(\.1).map(\.0)
    }

    @Test(
        arguments: [
            (.hours(.week), ["hours of the week"]), (.hours(.month), ["hours of the month"]),
            (.hours(.year), ["hours of the year"]), (.attendance(.week), ["rate of the week"]),
            (.attendance(.month), ["rate of the month"]),
            (.attendance(.year), ["rate of the year"]), (.remaining, ["remaining days"]),
            (.other(training, .week), ["calendar"]), (.others(.week), []), (.settings(nil), []),
        ] as [(Place.Open, [String])]
    )
    func `only the figure that has been tapped is open`(open: Place.Open, names: [String]) throws {
        #expect(openFigures(try #require(scenario.home(after: []).figures)).isEmpty)
        let page = try #require(scenario.home(after: [.tap(open)]).figures)
        #expect(openFigures(page) == names)
    }

    @Test(
        arguments: [
            (.week, nil), (.month, .hours(.month)), (.year, .hours(.year)),
        ] as [(Period.Unit, Place.Open?)]
    )
    mutating func `a calendar that has got a role elsewhere is no other calendar any more`(
        unit: Period.Unit,
        behind: Place.Open?,
    ) throws {
        let steps = [behind.map(Step.tap), .tap(.other(Self.training, unit))]
        #expect(scenario.home(after: steps).figures?.opened != nil)
        scenario.assign(.work, to: "Training")
        let page = try #require(scenario.home(after: steps).figures)
        #expect(page.opened == nil && page.others?.all.isEmpty != false)
        #expect(page == scenario.home(after: [behind.map(Step.tap)]).figures)
    }

    @Test
    mutating func `the list comes back when the calendar in its place has got a role elsewhere`() {
        scenario.addOther("Study", 18..<20, on: scenario.today)
        let list = Step.tap(.others(.month))
        let steps = [list, .tap(.other(Self.training, .month))]
        #expect(scenario.home(after: steps).figures?.opened != nil)
        scenario.assign(.work, to: "Training")
        #expect(scenario.home(after: steps) == scenario.home(after: [list]))
    }

    @Test
    func `before the first reading a calendar stays open`() {
        var screen = Screen.on(scenario.today)
        screen.take(.tap(.other(Self.training, .week)), at: start)
        let state = OpenState(of: screen, at: start, scenario.unread)
        #expect(state.open == .other(Self.training, .week))
    }

    @Test(arguments: [.other(training, .week), .work(.month), .work(.year)] as [Place.Open])
    func `a title closes in the frame in which the figures turn to another period`(
        open: Place.Open
    ) {
        var scenario = scenario
        // Two titles in each period, of which one can be open.
        for period in -1...0 {
            let day = Period(open.unit, containing: scenario.today).advanced(by: period)
                .days.lowerBound
            for (hour, title) in [(8, "Event"), (18, "Ride")] {
                scenario.add(title, on: day, at(hour)..<at(hour + 2), in: Scenario.work)
                scenario.add(title, on: day, at(hour)..<at(hour + 2), in: "Training")
            }
        }
        var screen = scenario.screen(open)
        screen.take(.title(EventTitle("Event")), at: start + 1)
        let before = scenario.home(on: screen, at: start + 2).figures
        screen.take(.move(-1), at: start + 2)
        let after = scenario.home(on: screen, at: start + 9).figures
        #expect(before?.opened != after?.opened && before?.others?.name != after?.others?.name)
        for count in 0...60 {
            let shown = scenario.home(on: screen, at: start + 2 + Double(count) * frame).figures
            let hasTurned = shown?.others?.name == after?.others?.name
            #expect(shown?.opened == (hasTurned ? after : before)?.opened)
        }
    }

    @Test
    func `a title is open as long as the strip shows its period, also under a finger`() {
        var screen = scenario.screen(.other(Self.training, .week))
        let title = { (screen: Screen, moment: Date) in
            OpenState(of: screen, at: moment, scenario.facts).title
        }
        screen.take(.title(EventTitle("Event")), at: start)
        screen.scroll(.touched(0), at: start + 2)
        for (way, name) in [(5.0, "Event"), (60, nil), (0, nil)] {
            screen.scroll(.moved(way), at: start + 2)
            #expect(title(screen, start + 2)?.text == name)
        }
    }

    @Test
    func `days are seen as long as they open or close`() {
        var screen = Screen.on(scenario.today)
        let state = { (screen: Screen, time: Date) in
            OpenState(of: screen, at: time, scenario.facts)
        }
        screen.take(.tap(.attendance(.month)), at: start)
        #expect(state(screen, start).showsRates && state(screen, start).openHours.isEmpty)
        let open = screen.restsFrom(at: start)
        screen.take(.tap(.hours(.week)), at: open)
        #expect(state(screen, open).showsRates && state(screen, open).openHours == [.week])
        #expect(!state(screen, screen.restsFrom(at: start)).showsRates)
        #expect(state(screen, screen.restsFrom(at: start)).openHours == [.week])
    }

    @Test(arguments: [.month, .year] as [Period.Unit])
    func `hours are seen as long as they give their place to something else`(unit: Period.Unit) {
        let others: [Place.Open?] =
            [nil, .attendance(unit), .others(unit), .other(Self.training, unit), .settings(nil)]
        var scenario = scenario
        scenario.addOther("Training", 18..<20, on: scenario.today)
        let facts = scenario.facts
        for next in others {
            var screen = Screen.on(scenario.today)
            screen.take(.tap(.hours(unit)), at: start)
            let open = screen.restsFrom(at: start)
            #expect(OpenState(of: screen, at: open, facts).openHours == [unit])
            screen.take(next.map(Step.tap) ?? .tap(.hours(unit)), at: open)
            #expect(OpenState(of: screen, at: open, facts).openHours == [unit])
            let rest = screen.restsFrom(at: open)
            #expect(rest > open && OpenState(of: screen, at: rest, facts).openHours.isEmpty)
        }
    }
}

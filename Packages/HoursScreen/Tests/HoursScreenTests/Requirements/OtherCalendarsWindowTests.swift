import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Which of the other calendars a window names.
struct OtherCalendarsWindowTests {
    private static let titles = [
        "Garden", "Choir", "Study", "Training", "Errands", "Family", "Music", "Books", "Football",
    ]
    private static let sheet = 1_120.0

    /// The title of each calendar with its hours in the present week: 1 for the first one, 2 for
    /// the next one, and so on.
    private var scenario = Scenario()

    init() { scenario = calendars(5) }

    /// Returns a scenario with a number of calendars, in the order of their hours in the year.
    private func calendars(_ count: Int) -> Scenario {
        var other = Scenario()
        for (index, title) in Self.titles.prefix(count).enumerated() {
            other.addOther(title, 8..<(9 + index), on: other.today)
            for day in [Day(24, 11, 2_026), Day(25, 11, 2_026)] {
                other.addOther(title, 1..<(23 - index), on: day)
            }
        }
        return other
    }

    private func week(_ calendar: String) -> Step { .tap(.other(CalendarID(calendar), .week)) }

    /// Returns the calendars that stand on the sheet, with the number of the others.
    private func grid(_ scenario: Scenario, after steps: Step...) -> [String] {
        let line = scenario.figures(after: steps)?.others?.grid
        return (line?.figures.map(\.name) ?? []) + [line?.rest?.text].compactMap(\.self)
    }

    /// Returns those that stand in the line of a page in which a number of them has room.
    private func line(_ count: Int, after steps: Step...) -> [String] {
        let line = scenario.figures(in: 756, after: steps)?.others?
            .page { $0.figures.count <= count }
        return (line?.figures.map(\.name) ?? []) + [line?.rest?.text].compactMap(\.self)
    }

    @Test
    func `five calendars have a place on the sheet, of more the last place counts the others`() {
        #expect(grid(scenario) == ["Garden", "Choir", "Study", "Training", "Errands"])
        #expect(grid(calendars(6)) == ["Garden", "Choir", "Study", "Training", "+2"])
        #expect(grid(calendars(9)) == ["Garden", "Choir", "Study", "Training", "+5"])
    }

    @Test
    func `their number leads to the next ones, and behind the last to the first again`() throws {
        let nine = calendars(9)
        let next = try #require(nine.figures()?.others?.grid?.rest)
        #expect(next.step == .tap(.others(.week)) && next.spoken == "More calendars")
        let step = try #require(next.step)
        #expect(grid(nine, after: step) == ["Errands", "Family", "Music", "Books", "+5"])
        #expect(grid(nine, after: step, step) == ["Football", "+8"])
        #expect(grid(nine, after: step, step, step) == grid(nine))
        #expect(nine.window(after: [step]).place.open == nil)
    }

    @Test
    func `[SR-a12787a3bdfc/AK-tdwg] one that is opened in the menu stands in the first place`() {
        #expect(line(2) == ["Garden", "Choir", "+3"])
        #expect(line(2, after: week("Errands")) == ["Errands", "Garden", "+3"])
        #expect(line(2, after: week("Choir")) == ["Garden", "Choir", "+3"])
        #expect(
            grid(calendars(9), after: week("Books"))
                == ["Books", "Garden", "Choir", "Study", "+5"]
        )
    }

    @Test
    func `[SR-a12787a3bdfc/AK-fz4j] the number of the others shows the next of them`() {
        let next = Step.tap(.others(.week))
        #expect(line(2, after: next) == ["Study", "Training", "+3"])
        #expect(line(2, after: next, next) == ["Errands", "+4"])
        #expect(line(2, after: next, next, next) == line(2))
        // Nothing changes its place when the person opens one of those on show.
        #expect(line(2, after: next, week("Study")) == ["Study", "Training", "+3"])
        #expect(line(2, after: next, week("Garden")) == ["Garden", "Study", "+3"])
        #expect(line(9, after: next, next) == Self.titles.prefix(5).map(\.self))
        // One of them always stands there, however little room there is.
        #expect(line(0, after: next) == ["Choir", "+4"])
    }

    @Test(arguments: [756, sheet])
    func `[SR-a12787a3bdfc/AK-ywk8] they stay beside all but a rate and the settings`(
        width: Double
    ) {
        let hours = { [scenario] (steps: Step...) -> String? in
            scenario.figures(in: width, after: steps)?.others?.all.first?.hours.content
        }
        let (month, back) = (Step.tap(.hours(.month)), Step.tap(.hours(.week)))
        #expect(hours() == "1")
        #expect(hours(.tap(.hours(.year))) == "45" && hours(month, back) == "1")
        #expect(hours(.tap(.attendance(.week))) == nil && hours(.tap(.remaining)) == nil)
    }

    @Test(arguments: [440, 756, sheet])
    func `[SR-a12787a3bdfc/AK-w1q6] the settings take their place in every window`(width: Double) {
        let settings = Step.tap(.settings(nil))
        #expect(scenario.figures(in: width, after: [settings])?.others == nil)
        #expect(scenario.figures(in: width, after: [settings, settings])?.others != nil)
        let screen = scenario.window(width, after: [.tap(.hours(.month)), settings])
        let covered = { [scenario] (time: Double) in
            scenario.home(on: screen, at: start + time).figures?.coveredOthers
        }
        #expect(covered(0.1)?.name.title == "October" && covered(9) == nil)
    }

    @Test
    func `[SR-a12787a3bdfc/AK-bzcg] the opened days take their place in a narrow window`() {
        let hours = Step.tap(.hours(.week))
        #expect(scenario.figures(in: 440)?.others?.isPaged == false)
        #expect(scenario.figures(in: 756)?.others?.isPaged == true)
        #expect(scenario.figures(in: 440, after: [hours])?.others == nil)
        #expect(scenario.figures(in: 440, after: [hours, hours])?.others != nil)
        // A window that gets wide shows both.
        var screen = scenario.window(440, after: [hours])
        screen.adapt(to: .window(Self.sheet), at: start)
        #expect(scenario.home(on: screen, at: start + 9).figures?.others?.all.count == 5)
    }

    @Test(arguments: [Place.Open.attendance(.month), .remaining])
    func `while a rate comes they fade with the period that it is open for`(open: Place.Open) {
        let screen = scenario.window(after: [.tap(.hours(.month)), .tap(open)])
        let covered = { [scenario] (time: Double) in
            scenario.home(on: screen, at: start + time).figures?.coveredOthers
        }
        #expect(covered(0.1)?.name.title == "October" && covered(9) == nil)
    }

    @Test
    func `a list that was open in a narrow window gives way to the pages of a wide one`() {
        var screen = scenario.window(440, after: [.tap(.others(.month))])
        screen.adapt(to: .window(756), at: start)
        let page = scenario.home(on: screen, at: start + 9).figures
        #expect(page?.others?.closing == nil && page?.others?.name.title == "October")
        #expect(page?.month.hours.isOpen == true && page?.parts?.content?.isEmpty == false)
    }

    @Test(
        arguments: [
            (nil, .week), (.hours(.week), .week), (.attendance(.month), .month),
            (.attendance(.year), .year), (.settings(nil), .week), (.hours(.year), .year),
        ] as [(Place.Open?, Period.Unit)]
    )
    func `a menu names all of them, whatever has their place`(
        open: Place.Open?,
        unit: Period.Unit,
    ) {
        for width in [440, 756, Self.sheet] {
            let page = scenario.figures(in: width, after: [open.map(Step.tap)])
            #expect(page?.allOthers.map(\.name) == Self.titles.prefix(5).map(\.self))
            let garden = Step.tap(.other(CalendarID("Garden"), unit))
            #expect(page?.allOthers.first?.step == garden)
            #expect(page?.allOthers.contains(where: \.isOpen) == false)
        }
        let choir = scenario.figures(in: 440, after: [week("Choir")])?.allOthers
        #expect(choir?.map(\.isOpen) == [false, true, false, false, false])
        #expect(scenario.home(after: []).figures?.allOthers.isEmpty == true)
    }
}

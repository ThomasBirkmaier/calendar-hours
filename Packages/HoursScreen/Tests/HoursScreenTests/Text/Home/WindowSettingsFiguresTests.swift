import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the figures say and do while the settings of a window are open.
struct WindowSettingsFiguresTests {
    private static let settings = Step.tap(.settings(nil))

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(40)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Period(.week, containing: scenario.today).days)
    }

    @Test(arguments: [440.0, 756, 1_120])
    func `[SR-8cd854aef6d3/AK-kwwv] [SR-8cd854aef6d3/AK-kz2y] each figure leads to its sentence`(
        width: Double
    ) throws {
        let page = try #require(scenario.figures(in: width, after: [Self.settings]))
        let hours = [page.week.hours, page.month.hours, page.year.hours].map(\.step)
        #expect(hours.allSatisfy { $0 == .tap(.settings(.calendars(.work))) })
        #expect(page.week.onSite?.rate.step == .tap(.settings(.calendars(.commute))))
        #expect(page.year.onSite?.rate.step == .tap(.settings(.calendars(.commute))))
        #expect(page.month.onSite?.rate.step == .tap(.settings(.goal)))
        #expect(page.month.onSite?.remaining?.step == .tap(.settings(.goal)))
        #expect(page.week.hours.isButton)
        let asked = scenario.figures(in: width, after: [Self.settings, page.month.hours.step])
        guard case .settings(let settings) = asked?.opened else {
            Issue.record("The settings are closed.")
            return
        }
        #expect(settings.sentences[0].words[0].isOpen)
        let phone = try #require(scenario.home(after: [Self.settings]).figures)
        #expect(phone.month.hours.step == .tap(.hours(.month)))
    }

    @Test
    func `what stands beside the figures leads to its sentence as well`() {
        let screen = scenario.window(after: [Self.settings])
        let state = OpenState(of: screen, at: start + 9, scenario.facts)
        let training = CalendarID("Training")
        let questions: [(Place.Open, Place.Question?)] = [
            (.work(.month), .calendars(.work)), (.others(.week), .others),
            (.other(training, .year), .others), (.settings(.goal), .goal),
        ]
        for (target, question) in questions {
            #expect(state.step(to: target) == .tap(.settings(question)))
        }
    }

    @Test(arguments: [440.0, 1_120])
    func `the way back to today stands in the toolbar meanwhile`(width: Double) {
        let steps = [Self.settings, .visit(week: Weeks.number(of: scenario.today) - 4)]
        let page = scenario.figures(in: width, after: steps)
        #expect(page?.today?.button.tap == .step(.today))
        #expect(scenario.home(after: steps).figures?.today == nil)
        #expect(scenario.figures(in: width, after: [Self.settings])?.today == nil)
    }

    @Test(arguments: [0, -1])
    func `the week that a change shows is not read, so the toolbar keeps what it has`(
        weeks: Int
    ) throws {
        let week = Weeks.number(of: scenario.today) + weeks
        var screen = scenario.window(after: [Self.settings, .visit(week: week)])
        let rest = max(screen.restsFrom(at: start), start)
        let before = try #require(scenario.home(on: screen, at: rest).figures)
        let change = TargetChange(target: .hours(30), month: Month(3, of: 2_026))
        screen.show(.target(change), in: scenario.settings, scenario.facts, at: rest)
        let there = try #require(scenario.home(on: screen, at: rest + 1).figures)
        #expect(there.month.name.title == "March")
        #expect(there.today == before.today && there.notices == before.notices)
        // A hand that takes the strip reads the week, so the way back comes.
        screen.scroll(.touched(0), at: rest + 1)
        let read = try #require(scenario.home(on: screen, at: rest + 1.1).figures)
        #expect(read.month.name.title == "March" && read.today != nil && read.notices.isEmpty)
    }
}

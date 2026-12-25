import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct WeekPageTests {
    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Day(28, 9, 2_026)...Day(18, 10, 2_026))
    }

    @Test
    func `an ordinary week has all its figures and needs no more words`() {
        let week = scenario.week()
        #expect(week.name.title == "This week" && week.name.dates == "12 – 18 Oct")
        #expect(week.hours.actual == .known("37.5") && week.hours.behindActual == "/ 36")
        #expect(week.difference == .nothing)
        #expect(week.rateTitle == "On site")
        #expect(week.onSite?.rate.percent == .known("60%") && week.onSite?.rate.part == 0.6)
        #expect(!week.hours.isZero && week.note == nil)
    }

    @Test
    func `the title of the rates stands once, above that of the week`() throws {
        let page = try #require(scenario.home(after: [.tap(.attendance(.month))]).figures)
        #expect(page.week.rateTitle == "On site")
        let widget = try scenario.widget(.medium)
        #expect(widget.rows.allSatisfy { $0.onSite != nil })
        let others = texts(in: page.month) + texts(in: page.year) + texts(in: widget.rows)
        #expect(!others.contains("On site"))
    }

    @Test
    func `the figures tell of the week of the day under the cursor`() {
        let week = scenario.week(of: Day(4, 10, 2_026))
        #expect(week.name.title == "Week 40" && week.name.dates == "28 Sep – 4 Oct")
        #expect(week.hours.actual == .known("37.5"))
    }

    @Test
    func `the difference stands there from the first pull at the week until it has closed`() {
        var screen = Screen.on(scenario.today)
        let difference = { (screen: Screen, time: Date) in
            scenario.home(on: screen, at: time).figures?.week.difference.content?.text
        }
        screen.drag(.begins(.down), at: start)
        #expect(difference(screen, start) == nil)
        screen.drag(.moves(20), at: start)
        #expect(difference(screen, start) == "+1.5" && screen.place.open == nil)
        screen.drag(.ends(speed: 0), at: start)
        #expect(difference(screen, start) == "+1.5")
        #expect(difference(screen, screen.restsFrom(at: start)) == nil)
    }

    @Test
    func `a tap opens what the figures are made of`() {
        let week = scenario.week()
        #expect(week.hours.step == .tap(.hours(.week)))
        #expect(week.onSite?.rate.step == .tap(.attendance(.week)))
    }

    @Test
    func `before the first reading the week has only its name`() {
        let unread = scenario.unread
        let state = scenario.state(.hours(.week))
        let week = WeekPage(of: scenario.today, state, unread, .british)
        #expect(week.name.title == "This week")
        #expect(week.hours.actual == .waiting && week.hours.target == .waiting)
        #expect(week.hours.behindActual == nil)
        #expect(week.difference == .waiting && week.onSite?.rate.percent == .waiting)
        #expect(!week.hours.isZero && week.onSite?.rate.part == 0 && week.note == nil)
        let spoken = [week.hours.spoken, week.onSite?.rate.spoken]
        #expect(spoken == Array(repeating: "This week, 12 to 18 October", count: 2))
    }

    @Test
    func `without a target the hours have their unit`() {
        var scenario = scenario
        scenario.settings = Scenario().settings
        let week = scenario.week(beside: .hours(.week))
        #expect(week.hours.target == .nothing && week.difference == .nothing)
        #expect(week.hours.behindActual == "h")
        let words = "actual 37.5 hours, with the commute 39.8 hours"
        #expect(week.hours.spoken == "This week, 12 to 18 October: \(words)")
    }

    @Test(arguments: [
        (Day(19, 10, 2_026), "Nothing planned yet", "no days yet"),
        (Day(21, 9, 2_026), "Nothing recorded", "no recorded days"),
    ])
    func `an empty week says whether it lies ahead`(day: Day, words: String, rate: String) {
        let week = scenario.week(of: day)
        #expect(week.hours.isZero && week.hours.actual == .known("0"))
        #expect(week.note == .empty(words))
        #expect(week.onSite?.rate.percent == .nothing && week.rateTitle == "On site")
        #expect(week.onSite?.rate.spoken == "\(week.name.spoken): \(rate)")
    }

    @Test
    mutating func `an empty week with an event of another kind is not empty`() {
        scenario.addCommute(on: Day(19, 10, 2_026))
        let week = scenario.week(of: Day(19, 10, 2_026))
        #expect(week.hours.isZero && week.note == nil)
    }
}

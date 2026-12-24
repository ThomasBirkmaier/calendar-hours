import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the app shows to somebody who has selected no commute title.
struct WithoutDaysOnSiteTests {
    private static let units = Period.Unit.allCases
    /// Everything that can be open and says something about days on site when they are counted.
    private static let opens: [Place.Open?] =
        [nil, .remaining, .settings(nil), .settings(.goal), .settings(.titles(.commute))]
        + units.flatMap { [.hours($0), .attendance($0), .others($0)] }

    private var scenario = Scenario()

    init() throws {
        try scenario.setTarget(37, 30)
        scenario.setGoal(60)
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(14, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(9, 10, 2_026)...Day(9, 10, 2_026))
        scenario.addOther("Training", 18..<20, on: scenario.today)
        scenario.select("Commute", in: .commute, isSelected: false)
    }

    /// Returns all texts in a value.
    private func texts(in value: Any) -> [String] {
        if let text = value as? String { return [text] }
        return Mirror(reflecting: value).children.flatMap { texts(in: $0.value) }
    }

    /// Returns the texts that say something about days on site, a rate or a commute.
    ///
    /// “Commute” is also the title of an event, which is work here. One sentence of the settings
    /// leads to the titles, and above them stands what a choice does.
    private func telling(_ texts: [String]) -> [String] {
        let words = ["site", "home", "commute", "percent", "goal", "%"]
        let allowed = ["Days on site are", "Choose the titles of your commute."]
        return texts.filter { text in
            let rest = text.replacing("Commute", with: "").lowercased()
            return words.contains(where: rest.contains) && !allowed.contains(where: text.hasPrefix)
        }
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-b42d] no view shows an attendance rate`() throws {
        let page = try #require(scenario.home(after: []).figures)
        #expect([page.week.onSite, page.month.onSite, page.year.onSite] == [nil, nil, nil])
        scenario.select("Commute", in: .commute)
        let used = try #require(scenario.home(after: []).figures)
        let rates = [used.week.onSite, used.month.onSite, used.year.onSite]
        #expect(rates.compactMap { $0?.rate.percent.content }.count == 3)
        #expect(!telling(texts(in: used)).isEmpty)
    }

    @Test
    func `[SR-07caefd9bcf7/AK-rz93] the month shows neither the goal nor remaining days`() {
        #expect(scenario.settings.onSiteGoal?.percent == 60)
        for open in [nil, Place.Open.hours(.month)] {
            #expect(scenario.row(.month, beside: open).onSite == nil)
        }
    }

    @Test
    func `[SR-07caefd9bcf7/AK-tdjk] a day of the opened week is neither on site nor at home`() {
        let days = scenario.week(beside: .hours(.week)).days.content ?? []
        #expect(days.map(\.hours).prefix(3) == [.known("8.5"), .known("8.25"), .known("8.75")])
        #expect(days.allSatisfy { $0.kind == nil })
    }

    @Test
    func `[SR-07caefd9bcf7/AK-zw25] a day without an event says nothing about a commute`() {
        let friday = scenario.week(beside: .hours(.week)).days.content?.last
        #expect(friday?.noEvents == "No work" && friday?.spoken == "Friday, 16 October: no work")
        #expect(scenario.page(of: Day(16, 10, 2_026)).noEvents == "No work")
    }

    @Test(arguments: [nil, .attendance(.week), .attendance(.month)] as [Place.Open?])
    mutating func `[SR-07caefd9bcf7/AK-c402] all days of the week are drawn in the same way`(
        open: Place.Open?
    ) throws {
        scenario.events.removeAll { $0.title == EventTitle("Hiking") }
        scenario.addOrdinaryDays(Day(15, 10, 2_026)...Day(16, 10, 2_026))
        let line = try #require(scenario.widget(.medium).rows.first?.week)
        #expect(line.blocks.map(\.isOnSite) == Array(repeating: false, count: 5))
        // Until now, days on site were counted and maybe a rate was open.
        scenario.select("Commute", in: .commute)
        var screen = scenario.screen(open)
        let rest = screen.restsFrom(at: start)
        scenario.select("Commute", in: .commute, isSelected: false)
        screen.follow(scenario.facts, at: rest)
        let week = Period(.week, containing: scenario.today)
        let column = try #require(WeekColumn(week, scenario.facts))
        let picture = StripPicture(
            [Weeks.number(of: scenario.today): column],
            today: scenario.today,
            formats: .british,
        )
        let end = max(screen.restsFrom(at: rest), rest).timeIntervalSince(rest)
        for seconds in stride(from: 0, through: end + frame, by: frame) {
            let marks = picture.marks(on: screen.scale(at: rest + seconds))
            let days = marks.filter { $0.block != nil || $0.dot != nil }
            #expect(days.count == 5)
            #expect(days.allSatisfy { $0.isOutlined && $0.tone == .home })
            #expect(days.allSatisfy { $0.opacity == 1 })
        }
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-ktj8] the medium widget shows no attendance rate`() throws {
        let widget = try scenario.widget(.medium)
        #expect(widget.rows.map(\.id) == [.week, .month, .year])
        #expect(widget.rows.allSatisfy { $0.onSite == nil })
        #expect(telling([widget.spoken, widget.text]).isEmpty)
        scenario.select("Commute", in: .commute)
        #expect(try scenario.widget(.medium).rows.allSatisfy { $0.onSite != nil })
    }

    @Test
    func `[SR-07caefd9bcf7/AK-w4qf] the settings show no goal`() {
        #expect(!scenario.sentences.contains { $0.contains("Goal") })
        #expect(scenario.settingsPage.sentences.map(\.id).last == .targets)
        let page = SettingsPage(scenario.shown, .goal, scenario.facts, .british)
        #expect(page.question == nil)
    }

    @Test
    func `[SR-07caefd9bcf7/AK-nnc0] VoiceOver speaks the hours and events of a day`() {
        var scenario = scenario
        let monday = Day(11, 1, 2_027)
        scenario.today = monday
        scenario.add("Project work", on: monday, at(8)..<at(12))
        let spoken = scenario.elements(.hours(.week)).map(\.spoken)
        let words = "Monday, 11 January: 4 hours, Project work from 08:00 to 12:00"
        #expect(spoken.contains(words))
    }

    @Test(arguments: opens)
    func `nothing on the screen says anything about days on site`(open: Place.Open?) {
        for steps in [[open.map(Step.tap)], [open.map(Step.tap), .day(scenario.today), .rules]] {
            let page = scenario.home(after: steps)
            #expect(telling(texts(in: page)).isEmpty)
            #expect(telling(texts(in: SpokenHome(page))).isEmpty)
        }
    }

    @Test
    mutating func `[SR-07caefd9bcf7/AK-qtmy] a rate goes with the last commute title`() throws {
        scenario.select("Commute", in: .commute)
        #expect(scenario.week().onSite?.rate.percent == .known("67\u{202F}%"))
        try scenario.tap("Commute", for: .commute)
        #expect(scenario.settings.titles(in: .commute).isEmpty && scenario.week().onSite == nil)
    }

    @Test
    func `[SR-07caefd9bcf7/AK-mngk] nothing of it is there before the first reading`() throws {
        let shown = scenario.shown
        for open in Self.opens {
            let screen = scenario.screen(open)
            let page = HomePage(screen, at: start, shown, scenario.unread, .british)
            let figures = try #require(page.figures)
            #expect(figures.week.onSite == nil && figures.month.onSite == nil)
            #expect(figures.year.onSite == nil)
        }
    }
}

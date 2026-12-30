import HoursCore
import Testing

@testable import HoursScreen

/// The round widgets with several periods.
struct WidgetRoundTests {
    private static let forms = [WidgetPage.Form.roundMonth, .roundWeek]

    private var scenario = Scenario()

    /// Records days with a rate of 60 % in the week and in October and of 63 % in 2026.
    private mutating func addDays() {
        let week = Period(.week, containing: scenario.today).days
        let october = scenario.today.month.days
        scenario.addOrdinaryDays(week)
        let weekdays = Period(.year, containing: scenario.today).days
            .filter { $0.weekday.isWorkingDay && !week.contains($0) }
        let inMonth = weekdays.filter { october.contains($0) }
        let others = weekdays.filter { !october.contains($0) }
        for day in inMonth.prefix(15) + others.prefix(207) {
            scenario.add("Project", on: day, at(9)..<at(17))
        }
        for day in inMonth.prefix(9) + others.prefix(132) { scenario.addCommute(on: day) }
    }

    /// Returns the figures of a widget behind their letters, such as “M 60%”.
    private func figures(_ form: WidgetPage.Form) throws -> [String] {
        try #require(try scenario.widget(form).tally).entries
            .map { "\($0.letter) \($0.figure ?? "")" }
    }

    @Test
    mutating func `[SR-e99f88cf8e8b/AK-f67v] the rates of the month and of the year`() throws {
        addDays()
        #expect(try figures(.roundMonth) == ["M 60%", "Y 63%"])
        let tally = try #require(try scenario.widget(.roundMonth).tally)
        #expect(tally.subject == "on site" && tally.entries.map(\.id) == [.month, .year])
        #expect(tally.entries.allSatisfy { !$0.isFaint })
    }

    @Test
    mutating func `[SR-e99f88cf8e8b/AK-zn99] before them stands that of the week`() throws {
        addDays()
        #expect(try figures(.roundWeek) == ["W 60%", "M 60%", "Y 63%"])
        #expect(try scenario.widget(.roundWeek).tally?.subject == "on site")
    }

    @Test
    mutating func `[SR-e99f88cf8e8b/AK-vwm4] without days on site whole hours`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.addWork(from: Day(1, 10, 2_026), 152, 48)
        scenario.addWork(from: Day(1, 1, 2_026), 1_274, 30)
        #expect(try figures(.roundMonth) == ["M 153", "Y 1,427"])
        #expect(try scenario.widget(.roundMonth).tally?.subject == "hours")
    }

    @Test(arguments: [
        (at(0, 25), "0.4"), (at(9, 54), "9.9"), (at(9, 58), "10"), (at(10, 24), "10"),
    ])
    mutating func `[SR-e99f88cf8e8b/AK-p0r3] below ten hours there is a decimal place`(
        minutes: Int,
        text: String,
    ) throws {
        scenario.addWork(lasting: minutes, on: [scenario.today])
        scenario.assign(nil, to: Scenario.commute)
        #expect(try figures(.roundWeek) == ["W", "M", "Y"].map { "\($0) \(text)" })
    }

    @Test(arguments: forms, [Scenario.vacation, Scenario.commute])
    mutating func `[SR-e99f88cf8e8b/AK-fq8m] with a missing calendar only the cause`(
        form: WidgetPage.Form,
        calendar: String,
    ) throws {
        addDays()
        scenario.removeCalendar(calendar)
        let widget = try scenario.widget(form)
        #expect(widget.tally == nil && widget.rows.isEmpty)
        #expect(widget.note?.short == "Calendar missing")
        #expect(widget.spoken == "\(calendar) calendar missing: \(calendar)")
    }

    @Test
    mutating func `[SR-e99f88cf8e8b/AK-hj23] VoiceOver speaks each period with its rate`() throws {
        addDays()
        let sentences = "October: 60 percent on site. 2026: 63 percent on site"
        #expect(try scenario.widget(.roundMonth).spoken == sentences)
        #expect(try scenario.widget(.roundWeek).spoken.hasSuffix(sentences))
    }

    @Test
    mutating func `without days on site the hours that are certain stay`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.addWork(lasting: at(8), on: [scenario.today])
        scenario.removeCalendar(Scenario.vacation)
        #expect(try figures(.roundWeek) == ["W 8", "M 8", "Y 8"])
        let spoken = try scenario.widget(.roundWeek).spoken
        #expect(spoken.hasSuffix("Vacation calendar missing: Vacation"))
    }

    @Test
    mutating func `what says nothing yet steps back`() throws {
        #expect(try figures(.roundWeek) == ["W –", "M –", "Y –"])
        #expect(try scenario.widget(.roundWeek).tally?.entries.allSatisfy(\.isFaint) == true)
        scenario.assign(nil, to: Scenario.commute)
        #expect(try figures(.roundMonth) == ["M 0", "Y 0"])
        #expect(try scenario.widget(.roundMonth).tally?.entries.allSatisfy(\.isFaint) == true)
    }

    @Test
    mutating func `a period that is off has one word`() throws {
        try scenario.setTarget(36)
        scenario.assign(nil, to: Scenario.commute)
        scenario.addAllDay("Hiking", on: scenario.today.month.days)
        #expect(try figures(.roundWeek) == ["W Off", "M Off", "Y 0"])
    }

    @Test
    func `before the first reading there are letters and no figure`() throws {
        let schedule = WidgetSchedule(readingAt: scenario.time, clock: scenario.clock)
        let entry = try #require(schedule.entries.first)
        let widget = WidgetPage(.roundWeek, at: entry, scenario.unread, .british)
        let tally = try #require(widget.tally)
        #expect(tally.subject == "on site" && tally.entries.map(\.letter) == ["W", "M", "Y"])
        #expect(tally.entries.allSatisfy { $0.figure == nil && !$0.isFaint })
    }

    @Test
    func `no other widget has such a list, and it has no room for its age`() throws {
        for form in WidgetPage.Form.allCases where !Self.forms.contains(form) {
            #expect(try scenario.widget(form).tally == nil)
        }
        let seen = scenario.time(on: scenario.today, at(17))
        for form in Self.forms { #expect(try scenario.widget(form, seen: seen).age == nil) }
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-jd49] half an hour more rounds up`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.addWork(lasting: at(12, 30), on: [scenario.today])
        #expect(try figures(.roundMonth).first == "M 13")
    }

    @Test
    mutating func `[SR-e99f88cf8e8b/AK-tzk3] VoiceOver speaks the exact hours`() throws {
        scenario.assign(nil, to: Scenario.commute)
        scenario.addWork(from: Day(1, 10, 2_026), 152, 48)
        #expect(try figures(.roundMonth).first == "M 153")
        #expect(try scenario.widget(.roundMonth).spoken.contains("October: actual 152.8 hours"))
    }
}

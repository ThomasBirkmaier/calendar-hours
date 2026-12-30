import HoursCore
import Testing

@testable import HoursScreen

/// What stands beside each calendar on 14 October 2026.
struct CalendarChoiceTests {
    private var scenario = Scenario()

    private func choices(for role: CalendarRole) -> [CalendarChoice] {
        scenario.calendars(for: role).choices.content ?? []
    }

    /// Returns the calendars for a role as VoiceOver speaks them.
    private func spoken(for role: CalendarRole) -> [String] {
        choices(for: role).map(\.spoken)
    }

    /// Adds the same hours to a calendar in each of the four weeks before this one.
    private mutating func addWeeks(_ calendar: String, _ days: ClosedRange<Int>, until end: Int) {
        for monday in [
            Day(14, 9, 2_026), Day(21, 9, 2_026), Day(28, 9, 2_026), Day(5, 10, 2_026),
        ] {
            for day in days {
                scenario.add("Shift", on: monday.advanced(by: day), at(8)..<at(end), in: calendar)
            }
        }
    }

    @Test
    mutating func `[SR-3a21c3646743/AK-y2v2] the one with the most hours comes first`() {
        scenario.calendars = ["Choir", "Office", "Archive"]
        addWeeks("Choir", 1...1, until: 10)
        addWeeks("Office", 0...4, until: 16)
        #expect(choices(for: .work).map(\.name) == ["Office", "Choir", "Archive"])
        #expect(
            choices(for: .work).map(\.evidence?.text) == ["40\u{202F}h", "2\u{202F}h", nil]
        )
        #expect(
            spoken(for: .work) == [
                "Office, 40 hours a week", "Choir, 2 hours a week",
                "Archive",
            ]
        )
        #expect(
            choices(for: .work).map(\.id)
                == ["Office", "Choir", "Archive"].map { .device(CalendarID($0)) }
        )
    }

    @Test
    mutating func `commutes are known by their hours, as work is`() {
        scenario.calendars = ["Choir", "Car", Scenario.commute]
        addWeeks("Choir", 0...4, until: 9)
        addWeeks("Car", 1...1, until: 10)
        #expect(
            spoken(for: .commute) == [
                "Choir, 5 hours a week", "Car, 2 hours a week", "Commute", "None",
            ]
        )
        #expect(choices(for: .commute).map(\.week.count) == [7, 7, 0, 0])
    }

    @Test
    mutating func `an hour is as high in every calendar, and no bar gets too high`() {
        scenario.calendars = ["Choir", "Office", "Night watch", "Birthdays"]
        addWeeks("Choir", 1...1, until: 10)
        addWeeks("Office", 0...4, until: 16)
        addWeeks("Night watch", 5...6, until: 22)
        scenario.addAllDay("Birthday", on: Day(4, 8, 2_026)...Day(4, 8, 2_026), in: "Birthdays")
        let points = choices(for: .work)
            .map { $0.week.map { ($0 * CalendarChoice.heightOfWeek * 10).rounded() / 10 } }
        #expect(
            points == [
                [17.6, 17.6, 17.6, 17.6, 17.6, 0, 0], [0, 0, 0, 0, 0, 20, 20],
                [0, 4.4, 0, 0, 0, 0, 0], [],
            ]
        )
    }

    @Test
    mutating func `calendars that are missing are told from each other`() {
        scenario.assign(.work, to: "Side project")
        scenario.removeCalendar(Scenario.work)
        let missing = choices(for: .work).prefix(2)
        #expect(missing.map(\.name) == ["Office", "Side project"])
        #expect(Set(missing.map(\.id)).count == 2)
    }

    @Test
    mutating func `[SR-3a21c3646743/AK-d0sq] days off are known by their full days`() {
        scenario.calendars += ["Trips", "Birthdays", "Choir"]
        addWeeks("Trips", 0...4, until: 16)
        addWeeks("Choir", 1...1, until: 10)
        scenario.addAllDay("Hiking", on: Day(3, 8, 2_026)...Day(14, 8, 2_026), in: "Trips")
        scenario.addAllDay("Birthday", on: Day(4, 8, 2_026)...Day(4, 8, 2_026), in: "Birthdays")
        #expect(
            spoken(for: .vacation) == [
                "Trips, 10 full days this year", "Birthdays, 1 full day this year",
                "Choir", "Vacation", "None",
            ]
        )
        #expect(choices(for: .vacation).flatMap(\.week).isEmpty)
        let days = choices(for: .vacation).prefix(2).map(\.evidence?.text)
        #expect(days == ["10 full days", "1 full day"])
    }

    @Test
    func `all but the work can have no calendar, and nothing is said about that choice`() throws {
        #expect(spoken(for: .work) == ["Office"])
        let names = [CalendarRole.vacation: "Vacation", .holidays: "Holidays", .commute: "Commute"]
        for (role, name) in names {
            #expect(spoken(for: role) == [name, "None"])
            #expect(choices(for: role).map(\.state) == [.chosen, .open])
            let none = try #require(choices(for: role).last)
            #expect(none.id == .noCalendar && none.evidence == nil && none.week.isEmpty)
        }
    }

    @Test
    mutating func `as long as only a missing calendar has the role, “None” is not chosen`() {
        scenario.removeCalendar(Scenario.vacation)
        #expect(spoken(for: .vacation) == ["Vacation, missing", "None"])
        #expect(choices(for: .vacation).map(\.state) == [.chosen, .open])
    }

    @Test
    mutating func `“None” takes the place of a missing calendar as well`() throws {
        scenario.assign(.vacation, to: "Trips")
        #expect(choices(for: .vacation).map(\.name) == ["Trips", "Vacation", "None"])
        try scenario.tap("None", for: .vacation)
        #expect(scenario.sentences[1] == "Days off are in [no calendar]")
        #expect(choices(for: .vacation).map(\.state) == [.open, .chosen])
        // A second tap changes nothing.
        let settings = scenario.settings
        try scenario.tap("None", for: .vacation)
        #expect(scenario.settings == settings)
    }

    @Test
    func `[SR-3a21c3646743/AK-v041] the account stands only beside calendars with the same name`() {
        let calendars = [("Private", "Cloud"), ("Private", "Mail"), ("Projects", "Mail")]
            .map { name, account in
                DeviceCalendar(
                    id: CalendarID("\(name), \(account)"),
                    description: CalendarDescription(title: name, account: account),
                )
            }
        let days = Period(.week, containing: scenario.today).daysToRead(today: scenario.today)
        let snapshot = Snapshot(
            of: days,
            clock: scenario.clock,
            at: scenario.time,
            in: InventedStore(access: .granted, calendars: calendars, events: []),
        )
        let settings = SettingsDocument()
        let reading = Reading(snapshot, settings: settings)
        let use = CalendarUse(snapshot)
        let facts = Facts(reading, by: settings, at: scenario.moment, use: use)
        let choices = CalendarsPage(for: .work, settings, facts, .british).choices.content
        #expect(choices?.map(\.account) == ["Cloud", "Mail", nil])
        #expect(choices?.map(\.spoken) == ["Private, Cloud", "Private, Mail", "Projects"])
    }

    @Test
    mutating func `a device without calendars is told`() {
        #expect(scenario.calendars(for: .work).note == nil)
        scenario.calendars = []
        scenario.settings = SettingsDocument()
        #expect(scenario.calendars(for: .work).note == "This device has no calendars.")
        #expect(scenario.calendars(for: .vacation).choices == .known([]))
    }

    @Test
    mutating func `a device whose calendars all have another role is told`() {
        scenario.calendars = [Scenario.work]
        scenario.assign(nil, to: Scenario.vacation)
        let page = scenario.calendars(for: .vacation)
        #expect(page.choices == .known([]) && page.note == "All calendars are in use.")
    }

    @Test
    mutating func `nothing is offered before the calendars are known`() {
        let waiting = scenario.unread
        let page = CalendarsPage(for: .work, scenario.settings, waiting, .british)
        #expect(page.choices == .waiting && page.note == nil)
        scenario.access = .denied
        #expect(scenario.calendars(for: .work).choices == .withheld(.accessDenied))
    }
}

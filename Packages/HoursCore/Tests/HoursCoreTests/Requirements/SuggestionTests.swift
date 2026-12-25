import Foundation
import HoursCore
import Testing

@Suite("Suggest what calendars and titles stand for")
struct SuggestionTests {
    private var settings = SettingsDocument()

    @Test(
        arguments: [
            ("Arbeit", .work), ("Urlaub", .vacation), ("Deutsche Feiertage", .holidays),
            ("Work", .work), ("Vacation", .vacation), ("US Holidays", .holidays),
            ("My-JOB", .work),
        ] as [(String, CalendarRole)]
    )
    func `[SR-81baf2dad1e5/AK-cbq4] [SR-81baf2dad1e5/AK-vy2n] a name speaks for a role`(
        name: String,
        role: CalendarRole,
    ) {
        #expect(settings.suggestedRoles(for: [calendar(name)]) == [CalendarID(name): role])
    }

    @Test(arguments: ["Training", "Workouts", "Work and vacation", ""])
    func `[SR-81baf2dad1e5/AK-fz7t] [SR-81baf2dad1e5/AK-ry7v] other names speak for no role`(
        name: String
    ) {
        #expect(settings.suggestedRoles(for: [calendar(name)]).isEmpty)
    }

    @Test
    mutating func `once a calendar has a role nothing is suggested`() {
        settings.assign(.work, to: calendar("Office").description, at: .now)
        #expect(settings.suggestedRoles(for: [calendar("Work")]).isEmpty)
    }

    @Test
    mutating func `[SR-81baf2dad1e5/AK-d5hn] a role that is taken away is not suggested again`() {
        settings.assign(.vacation, to: calendar("Vacation").description, at: .now)
        settings.assign(nil, to: calendar("Vacation").description, at: .now)
        #expect(settings.assignedCalendars.isEmpty)
        #expect(settings.suggestedRoles(for: ["Vacation", "Work"].map(calendar)).isEmpty)
    }

    @Test
    func `[SR-295d8f228e62/AK-ndfw] only a title with a commute word is suggested`() {
        #expect(suggested(among: "Office commute", "Project work") == ["Office commute"])
    }

    @Test(arguments: [
        "Commute", "train", "PENDELN", "Fahrt", "Anfahrt", "Heimfahrt", "Zug", "Arbeitsweg",
    ])
    func `each commute word is enough for a suggestion`(title: String) {
        #expect(suggested(among: title, "Project work") == [title])
    }

    @Test
    func `[SR-295d8f228e62/AK-xf7z] a commute word can stand beside signs`() {
        #expect(suggested(among: "Zug: Fahrt ins Büro") == ["Zug: Fahrt ins Büro"])
    }

    @Test
    func `[SR-295d8f228e62/AK-sxv8] a part of a word is no commute word`() {
        #expect(suggested(among: "Training", "Rundfahrten").isEmpty)
    }

    @Test
    mutating func `once a commute title is selected nothing is suggested`() {
        settings.select(EventTitle("Way home"), in: .commute, isSelected: true, at: .now)
        #expect(suggested(among: "Office commute").isEmpty)
    }

    private func calendar(_ name: String) -> DeviceCalendar {
        DeviceCalendar(id: .init(name), description: .init(title: name, account: "Cloud"))
    }

    private func suggested(among titles: String...) -> [String] {
        var scenario = Scenario()
        for title in titles {
            scenario.add(title, on: .monday, at(8)..<at(9))
        }
        let options = TitleOption.options(
            for: .commute,
            in: scenario.events,
            rules: scenario.rules,
        )
        return settings.suggestedCommutes(among: options).map(\.title.text)
    }
}

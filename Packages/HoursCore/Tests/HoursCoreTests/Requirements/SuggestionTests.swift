import Foundation
import HoursCore
import Testing

@Suite("Suggest what the calendars hold")
struct SuggestionTests {
    private var settings = SettingsDocument()

    @Test(
        arguments: [
            ("Arbeit", .work), ("Urlaub", .vacation), ("Deutsche Feiertage", .holidays),
            ("Work", .work), ("Vacation", .vacation), ("US Holidays", .holidays),
            ("My-JOB", .work), ("COMMUTES", .commute), ("commuting", .commute),
            ("Pendeln", .commute),
        ] as [(String, CalendarRole)]
    )
    func `[SR-81baf2dad1e5/AK-cbq4] [SR-81baf2dad1e5/AK-vy2n] a name speaks for a role`(
        name: String,
        role: CalendarRole,
    ) {
        #expect(settings.suggestedRoles(for: [calendar(name)]) == [CalendarID(name): role])
    }

    @Test
    func `[SR-81baf2dad1e5/AK-c1ng] a name speaks for commutes, but not beside another role`() {
        let calendars = ["Commute", "Arbeitsweg", "Work commute"].map(calendar)
        let expected: [CalendarID: CalendarRole] = [
            CalendarID("Commute"): .commute, CalendarID("Arbeitsweg"): .commute,
        ]
        #expect(settings.suggestedRoles(for: calendars) == expected)
    }

    @Test(arguments: ["Train", "Zug", "Fahrt", "Commuter club"])
    func `names that also mean a journey or a hobby speak for no role`(name: String) {
        #expect(settings.suggestedRoles(for: [calendar(name)]).isEmpty)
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

    private func calendar(_ name: String) -> DeviceCalendar {
        DeviceCalendar(id: .init(name), description: .init(title: name, account: "Cloud"))
    }
}

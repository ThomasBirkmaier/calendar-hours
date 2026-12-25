import HoursCore
import Testing

@testable import HoursScreen

/// What the open settings say once no calendar has a role any more, although names speak for some.
struct LastRoleTests {
    private var scenario = Scenario()

    init() {
        scenario.settings = SettingsDocument()
        scenario.calendars = ["Work", "Vacation"]
    }

    /// Returns the settings with the choice of the calendars for a role.
    private func page(for role: CalendarRole) -> SettingsPage? {
        scenario.home(after: [.tap(.settings(.calendars(role)))]).settings
    }

    /// Returns the calendars for a role with their states.
    private func choices(for role: CalendarRole) -> [CalendarChoice] {
        guard case .calendars(let page) = page(for: role)?.question else { return [] }
        return page.choices.content ?? []
    }

    @Test(
        arguments: [
            (.work, "Work"), (.vacation, "Vacation"), (.vacation, "None"),
        ] as [(CalendarRole, String)]
    )
    mutating func `[SR-81baf2dad1e5/AK-d5hn] a role taken away is not proposed again`(
        role: CalendarRole,
        tapped: String,
    ) throws {
        scenario.assign(role, to: role == .work ? "Work" : "Vacation")
        try scenario.apply(try #require(choices(for: role).first { $0.name == tapped }).change)
        #expect(!choices(for: role).isEmpty)
        for choice in choices(for: role) {
            #expect(choice.state == (choice.id == .noCalendar ? .chosen : .open))
        }
        #expect(page(for: role)?.introduction == nil)
        #expect(
            page(for: role)?.sentences.prefix(2).map(\.written)
                == ["Work is in [no calendar]", "Days off are in [no calendar]"]
        )
        let button = scenario.home(after: [.tap(.settings(nil))]).figures?.settings
        #expect(button?.text == "Done")
    }
}

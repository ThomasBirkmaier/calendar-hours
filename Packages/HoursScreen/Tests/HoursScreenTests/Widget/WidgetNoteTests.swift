import HoursCore
import Testing

@testable import HoursScreen

struct WidgetNoteTests {
    private func missing(_ titles: [String]) -> WidgetPage.Note {
        let calendars = titles.map { title in
            (CalendarDescription(title: title, account: "Cloud"), CalendarRole.work)
        }
        return WidgetPage.Note(.missingCalendars(Dictionary(uniqueKeysWithValues: calendars)))
    }

    @Test
    func `a note has a shorter form for little room`() {
        let notes = [
            WidgetPage.Note(.accessDenied), WidgetPage.Note(.noWorkCalendar), missing(["Office"]),
            missing(["Office", "Shifts"]), .outdated,
        ]
        #expect(
            notes.map(\.text) == [
                "No calendar access", "Work calendar not chosen", "Work calendar missing",
                "Work calendars missing", "Open the app to refresh",
            ]
        )
        #expect(
            notes.map(\.short) == [
                "No access", "No work calendar", "Calendar missing", "Calendars missing",
                "Open app",
            ]
        )
        #expect(
            notes.map(\.spoken) == [
                "No calendar access", "Work calendar not chosen", "Work calendar missing: Office",
                "Work calendars missing: Office and Shifts", "Open the app to refresh",
            ]
        )
    }

    @Test
    func `an access that nobody has decided is missing as well`() {
        #expect(WidgetPage.Note(.accessUndecided) == WidgetPage.Note(.accessDenied))
    }
}

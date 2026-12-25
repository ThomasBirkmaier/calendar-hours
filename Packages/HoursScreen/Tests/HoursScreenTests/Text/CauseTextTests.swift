import HoursCore
import Testing

@testable import HoursScreen

struct CauseTextTests {
    private func missing(_ calendars: [String: CalendarRole]) -> CauseText {
        let descriptions = calendars.map { title, role in
            (CalendarDescription(title: title, account: "Cloud"), role)
        }
        return CauseText(.missingCalendars(Dictionary(uniqueKeysWithValues: descriptions)))
    }

    @Test
    func `an open access is asked for by the system`() {
        let text = CauseText(.accessUndecided)
        #expect(text.title == "No calendar access")
        #expect(
            text.detail == "Hours are read from your calendars. Nothing is ever changed there."
        )
        #expect(text.button.text == "Continue" && text.button.tap == .accessQuestion)
    }

    @Test
    func `a denied access is changed in the system settings`() {
        let text = CauseText(.accessDenied)
        #expect(text.title == "No calendar access" && text.detail != nil)
        #expect(text.button.text == "Open Settings" && text.button.tap == .systemSettings)
    }

    @Test
    func `without a work calendar the way leads to its choice`() {
        let text = CauseText(.noWorkCalendar)
        #expect(text.title == "Which calendar is for work?" && text.detail == nil)
        #expect(text.button.text == "Choose")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }

    @Test
    func `only a text with names of calendars can need fewer words`() {
        for cause in [Cause.accessUndecided, .accessDenied, .noWorkCalendar] {
            let text = CauseText(cause)
            #expect(text.titles == [text.title])
        }
    }

    @Test
    func `a missing calendar is named and the way leads to the choice of another one`() {
        let text = missing(["Vacation": .vacation])
        #expect(text.title == "Calendar missing: Vacation" && text.detail == nil)
        #expect(text.titles == [text.title, "Missing: Vacation"])
        #expect(text.button.text == "Choose")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
    }

    @Test
    func `missing calendars with the same name are named once, and one without a name is told`() {
        let namesakes = ["Cloud", "Mail"]
            .map { (CalendarDescription(title: "Office", account: $0), CalendarRole.work) }
        let same = Cause.missingCalendars(Dictionary(uniqueKeysWithValues: namesakes))
        #expect(CauseText(same).title == "Calendar missing: Office")
        #expect(WidgetPage.Note(same).short == "Calendar missing")
        #expect(missing(["": .holidays]).title == "Calendar missing: No name")
    }

    @Test
    func `all missing calendars are named, those with work first`() {
        let two = missing(["Vacation": .vacation, "Holidays": .holidays])
        #expect(two.title == "Calendars missing: Vacation and Holidays")
        #expect(two.titles == [two.title, "Missing: Vacation and Holidays"])
        #expect(two.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
        let four = missing([
            "Vacation": .vacation, "Shifts": .work, "Holidays": .holidays, "Office": .work,
        ])
        #expect(four.title == "Calendars missing: Office, Shifts, Vacation and Holidays")
        #expect(four.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }
}

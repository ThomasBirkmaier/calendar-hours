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
        #expect(text.title == "Which calendar holds your work?" && text.detail == nil)
        #expect(text.button.text == "Choose")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }

    @Test
    func `a missing calendar is named and the way leads to the choice of another one`() {
        let text = missing(["Vacation": .vacation])
        #expect(text.title == "Vacation calendar missing" && text.detail == nil)
        #expect(text.button.text == "Choose another")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
    }

    @Test
    func `all missing calendars are named, those with work first`() {
        let two = missing(["Vacation": .vacation, "Holidays": .holidays])
        #expect(two.title == "Vacation and Holidays calendars missing")
        #expect(two.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
        let four = missing([
            "Vacation": .vacation, "Shifts": .work, "Holidays": .holidays, "Office": .work,
        ])
        #expect(four.title == "Office, Shifts, Vacation and Holidays calendars missing")
        #expect(four.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }
}

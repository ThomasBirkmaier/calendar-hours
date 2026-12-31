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
    func `[SR-8a9bc32dd819/AK-kxmr] an open access is asked for by the system`() {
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
    func `in a window the button has the name that a Mac gives to these settings`() {
        let button = CauseText(.accessDenied, isInWindow: true).button
        #expect(button.text == "Open System Settings" && button.tap == .systemSettings)
        // The question of the system has the same words everywhere.
        let undecided = CauseText(.accessUndecided, isInWindow: true)
        #expect(undecided == CauseText(.accessUndecided))
    }

    @Test
    func `[SR-8277161abbbc/AK-byyz] without a work calendar the way leads to its choice`() {
        let text = CauseText(.noWorkCalendar)
        #expect(text.title == "Which calendar is for work?" && text.detail == nil)
        #expect(text.button.text == "Choose")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }

    @Test
    func `only names of calendars are spoken behind what is wrong`() {
        for cause in [Cause.accessUndecided, .accessDenied, .noWorkCalendar] {
            let text = CauseText(cause)
            #expect(text.spoken == text.title)
        }
    }

    @Test
    func `[SR-8277161abbbc/AK-wbj1] a missing calendar leads to the choice of another one`() {
        let text = missing(["Trips": .vacation])
        #expect(text.title == "Vacation calendar missing" && text.detail == nil)
        #expect(text.spoken == "Vacation calendar missing: Trips")
        #expect(text.button.text == "Choose")
        #expect(text.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
        #expect(missing(["": .holidays]).spoken == "Holiday calendar missing: No name")
        let commutes = missing(["Train": .commute, "Car": .commute])
        #expect(commutes.title == "Commute calendars missing")
        #expect(commutes.button.tap == .step(.tap(.settings(.calendars(.commute)))))
    }

    @Test
    func `missing calendars with the same name are counted, but named once`() {
        let namesakes = ["Cloud", "Mail"]
            .map { (CalendarDescription(title: "Office", account: $0), CalendarRole.work) }
        let same = Cause.missingCalendars(Dictionary(uniqueKeysWithValues: namesakes))
        #expect(CauseText(same).title == "Work calendars missing")
        #expect(CauseText(same).spoken == "Work calendars missing: Office")
        #expect(WidgetPage.Note(same).short == "Calendars missing")
    }

    @Test
    func `[SR-8277161abbbc/AK-hr8y] all missing calendars are spoken, those with work first`() {
        let two = missing(["Vacation": .vacation, "Holidays": .holidays])
        #expect(two.title == "Calendars missing")
        #expect(two.spoken == "Calendars missing: Vacation and Holidays")
        #expect(two.button.tap == .step(.tap(.settings(.calendars(.vacation)))))
        let last = missing(["Commute": .commute, "Holidays": .holidays])
        #expect(last.button.tap == .step(.tap(.settings(.calendars(.holidays)))))
        let four = missing([
            "Vacation": .vacation, "Shifts": .work, "Holidays": .holidays, "Office": .work,
        ])
        #expect(four.spoken == "Calendars missing: Office, Shifts, Vacation and Holidays")
        #expect(four.button.tap == .step(.tap(.settings(.calendars(.work)))))
    }
}

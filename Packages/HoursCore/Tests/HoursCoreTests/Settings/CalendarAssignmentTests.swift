import Foundation
import HoursCore
import Testing

@Suite("Calendars of the settings on this device")
struct CalendarAssignmentTests {
    private var settings = SettingsDocument()

    init() {
        settings.assign(.work, to: .init(title: "Project", account: "Cloud"), at: .distantPast)
    }

    @Test
    func `a calendar is found by title and account`() {
        let calendars = [
            device("1", title: "Project", account: "Company"),
            device("2", title: "Project", account: "Cloud"),
        ]
        let assignment = CalendarAssignment(settings, calendars: calendars)
        #expect(assignment.roles == [CalendarID("2"): .work])
        #expect(assignment.missing.isEmpty)
    }

    @Test
    func `an account with another title does not matter for a unique calendar`() {
        let calendars = [device("1", title: "Project", account: "Private")]
        let assignment = CalendarAssignment(settings, calendars: calendars)
        #expect(assignment.calendars(for: .work) == [CalendarID("1")])
    }

    @Test
    func `a calendar that is missing or not unique is reported`() {
        let twins = ["1", "2"].map { device($0, title: "Project", account: "Private") }
        for calendars in [[], twins] {
            let assignment = CalendarAssignment(settings, calendars: calendars)
            #expect(assignment.roles.isEmpty)
            #expect(assignment.missing == [.init(title: "Project", account: "Cloud")])
        }
    }

    @Test
    mutating func `the settings become the rules of the evaluation`() throws {
        settings.assign(.vacation, to: .init(title: "Away", account: "Cloud"), at: .distantPast)
        settings.assign(.holidays, to: .init(title: "Holidays", account: "Web"), at: .distantPast)
        settings.select(EventTitle("Commute"), in: .commute, isSelected: true, at: .distantPast)
        settings.select(EventTitle("Sick"), in: .sickness, isSelected: true, at: .distantPast)
        settings.select(
            EventTitle("Good Friday"),
            in: .holidays,
            isSelected: true,
            at: .distantPast,
        )
        try settings.setTarget(.hours(40), from: .january2027, at: .distantPast)
        let calendars = [
            device("w", title: "Project", account: "Cloud"),
            device("v", title: "Away", account: "Cloud"),
            device("h", title: "Holidays", account: "Web"),
        ]

        let rules = EvaluationRules(settings, calendars: .init(settings, calendars: calendars))
        #expect(rules.workCalendars == [CalendarID("w")])
        #expect(rules.vacationCalendars == [CalendarID("v")])
        #expect(rules.holidayCalendars == [CalendarID("h")])
        #expect(rules.commuteTitles == [EventTitle("Commute")])
        #expect(rules.sickTitles == [EventTitle("Sick")])
        #expect(rules.nonWorkingHolidays == [EventTitle("Good Friday")])
        #expect(rules.targets.target(on: .monday) == .hours(40))
    }

    private func device(_ id: String, title: String, account: String) -> DeviceCalendar {
        DeviceCalendar(id: .init(id), description: .init(title: title, account: account))
    }
}

import Foundation
import HoursCore
import Testing

@Suite("Calendars of the settings on this device")
struct CalendarAssignmentTests {
    private static let phone = CalendarDescription(title: "Project", account: "Cloud")

    /// The same calendar as on the phone, in an account that has another title on this device.
    private let own = DeviceCalendar(
        id: .init("own"),
        description: .init(title: "Project", account: "Private"),
    )
    private var settings = SettingsDocument()

    init() {
        settings.assign(.work, to: Self.phone, at: .now)
    }

    @Test
    func `[SR-daa5cb1830db/AK-hs11] a calendar is found by title and account`() {
        let cloud = device("cloud", "Project", in: "Cloud")
        let assignment = CalendarAssignment(settings, calendars: [own, cloud])
        #expect(assignment.roles == [cloud.id: .work])
        #expect(assignment.missing.isEmpty)
        #expect(assignment.name(of: own) == own.description)
    }

    @Test
    func `[SR-daa5cb1830db/AK-bnnd] another account does not matter for a unique calendar`() {
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles == [own.id: .work])
        #expect(assignment.name(of: own) == Self.phone)
    }

    @Test(arguments: [[], ["Private", "Company"], ["Cloud", "Cloud"]])
    func `[SR-daa5cb1830db/AK-n490] a calendar that is not unique is missing`(accounts: [String]) {
        let calendars = accounts.enumerated().map { device("\($0)", "Project", in: $1) }
        let assignment = CalendarAssignment(settings, calendars: calendars)
        #expect(assignment.roles.isEmpty)
        #expect(assignment.missing == [Self.phone: .work])
    }

    @Test
    func `[SR-daa5cb1830db/AK-fj6c] a deleted calendar is not replaced by a namesake`() {
        let calendars = [own, device("private", "Household", in: "Cloud")]
        let assignment = CalendarAssignment(settings, calendars: calendars)
        #expect(assignment.roles.isEmpty)
        #expect(assignment.missing == [Self.phone: .work])
    }

    @Test
    func `[SR-daa5cb1830db/AK-pb5f] a calendar with a new title loses its role`() {
        let renamed = device("project", "Project 2027", in: "Cloud")
        let assignment = CalendarAssignment(settings, calendars: [renamed])
        #expect(assignment.roles.isEmpty)
        #expect(assignment.missing == [Self.phone: .work])
    }

    @Test
    mutating func `a calendar that is known itself does not stand in for a missing one`() {
        settings.assign(.vacation, to: own.description, at: .now)
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles == [own.id: .vacation])
        #expect(assignment.missing == [Self.phone: .work])
    }

    @Test
    mutating func `two missing calendars with the same title find none`() {
        settings.assign(.vacation, to: .init(title: "Project", account: "Web"), at: .now)
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles.isEmpty)
        #expect(assignment.missing.count == 2)
    }

    @Test(arguments: [nil, .vacation, .work] as [CalendarRole?])
    mutating func `a role changed on this device replaces the one of the other device`(
        role: CalendarRole?
    ) {
        for change in [nil, role] {
            let name = CalendarAssignment(settings, calendars: [own]).name(of: own)
            settings.assign(change, to: name, at: .now)
        }
        #expect(CalendarAssignment(settings, calendars: [own]).roles[own.id] == role)
        #expect(settings.assignedCalendars == (role.map { [Self.phone: $0] } ?? [:]))
    }

    private func device(_ id: String, _ title: String, in account: String) -> DeviceCalendar {
        DeviceCalendar(id: .init(id), description: .init(title: title, account: account))
    }
}

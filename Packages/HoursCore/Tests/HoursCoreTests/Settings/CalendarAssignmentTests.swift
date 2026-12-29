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
    }

    @Test
    func `[SR-daa5cb1830db/AK-bnnd] another account does not matter for a unique calendar`() {
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles == [own.id: .work])
        #expect(assignment.missing.isEmpty)
    }

    @Test(arguments: [[], ["Private", "Company"]])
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
    mutating func `a role on one of two namesakes does not make the other one unique`() {
        let club = device("club", "Project", in: "Club")
        settings.assign(.work, to: club.description, at: .now)
        let assignment = CalendarAssignment(settings, calendars: [own, club])
        #expect(assignment.roles == [club.id: .work])
        #expect(assignment.missing.isEmpty)
    }

    @Test
    mutating func `a role that was taken away does not stand in the way of a namesake`() {
        let former = CalendarDescription(title: "Project", account: "Web")
        settings.assign(.work, to: former, at: .now)
        settings.assign(nil, to: former, at: .now)
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles == [own.id: .work])
        #expect(assignment.missing.isEmpty)
    }

    @Test
    mutating func `two missing calendars with the same title find none`() {
        settings.assign(.vacation, to: .init(title: "Project", account: "Web"), at: .now)
        let assignment = CalendarAssignment(settings, calendars: [own])
        #expect(assignment.roles.isEmpty)
        #expect(assignment.missing.count == 2)
    }

    @Test(arguments: ["Cloud", "Private", "Web"])
    mutating func `[SR-daa5cb1830db/AK-h7vr] devices that chose the same calendar agree`(
        account: String
    ) {
        settings.assign(.work, to: own.description, at: .now)
        let calendar = device("project", "Project", in: account)
        let assignment = CalendarAssignment(settings, calendars: [calendar])
        #expect(assignment.roles == [calendar.id: .work])
        #expect(assignment.missing.isEmpty)
    }

    @Test(arguments: [nil, .vacation, .work] as [CalendarRole?])
    mutating func `[SR-73bb906900a3/AK-tv8s] [SR-daa5cb1830db/AK-swnb] a role is changed`(
        role: CalendarRole?
    ) {
        settings.assign(.work, to: own.description, at: .now)
        for change in [nil, role] {
            let assignment = CalendarAssignment(settings, calendars: [own])
            settings.assign(change, to: own, in: assignment, at: .now)
        }
        for calendar in [own, device("cloud", "Project", in: "Cloud")] {
            let assignment = CalendarAssignment(settings, calendars: [calendar])
            #expect(assignment.roles[calendar.id] == role)
            #expect(assignment.missing.isEmpty)
        }
    }

    @Test
    mutating func `a first role is stored under the name on this device`() {
        settings = SettingsDocument()
        let assignment = CalendarAssignment(settings, calendars: [own])
        settings.assign(.work, to: own, in: assignment, at: .now)
        #expect(settings.assignedCalendars == [own.description: .work])
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-k8xt] calendars that nothing tells apart share a role`() {
        let twins = ["one", "two"].map { device($0, "Project", in: "Cloud") }
        for role in [.work, nil, .vacation] as [CalendarRole?] {
            let assignment = CalendarAssignment(settings, calendars: twins)
            settings.assign(role, to: twins[1], in: assignment, at: .now)
            let next = CalendarAssignment(settings, calendars: twins)
            #expect(twins.allSatisfy { next.roles[$0.id] == role } && next.missing.isEmpty)
        }
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-c7wv] one of several namesakes stands for the one missing`()
    {
        let calendars = ["Company", "Private"].map { device($0, "Project", in: $0) }
        #expect(CalendarAssignment(settings, calendars: calendars).missing == [Self.phone: .work])
        for role in [.vacation, .work] as [CalendarRole] {
            let assignment = CalendarAssignment(settings, calendars: calendars)
            settings.assign(role, to: calendars[0], in: assignment, at: .now)
            let next = CalendarAssignment(settings, calendars: calendars)
            #expect(next.roles == [calendars[0].id: role])
            #expect(next.missing.isEmpty == (role == .work))
        }
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-q3s1] a role reaches no namesake that has lost its own`() {
        settings = SettingsDocument()
        let calendars = ["Cloud", "Private"].map { device($0, "Project", in: $0) }
        for role in [.work, nil] as [CalendarRole?] {
            let onPhone = CalendarAssignment(settings, calendars: calendars)
            settings.assign(role, to: calendars[0], in: onPhone, at: .now)
        }
        let onMac = CalendarAssignment(settings, calendars: [own])
        settings.assign(.work, to: own, in: onMac, at: .now)
        let onPhone = CalendarAssignment(settings, calendars: calendars)
        #expect(onPhone.roles == [calendars[1].id: .work])
    }

    private func device(_ id: String, _ title: String, in account: String) -> DeviceCalendar {
        DeviceCalendar(id: .init(id), description: .init(title: title, account: account))
    }
}

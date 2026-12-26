import Foundation
import HoursCore
import Testing

@Suite("Settings that iCloud has delivered to a device")
struct DeliveredSettingsTests {
    private static let earlier = Date(timeIntervalSinceReferenceDate: 0)
    private static let later = Date(timeIntervalSinceReferenceDate: 60)

    private var phone = SettingsDocument()
    private var mac = SettingsDocument()

    /// Returns the settings of a device after it has received those of another one.
    private static func settings(
        of device: SettingsDocument,
        receiving other: SettingsDocument,
    ) throws -> SettingsDocument {
        try device.merged(with: SettingsDocument(stored: other.stored()))
    }

    @Test
    mutating func `[SR-076b2c2da5c4/AK-qhhq] a weekly target applies from its month`() throws {
        var scenario = Scenario()
        try scenario.setTarget(40, from: .january2027)
        #expect(try scenario.shows(.month, of: Month.april2027.first).target == "176")
        try phone.setTarget(.hours(32), from: .april2027, at: Self.later)
        scenario.settings = try Self.settings(of: scenario.settings, receiving: phone)
        #expect(try scenario.shows(.month, of: Month.april2027.first).target == "140.8")
        #expect(try scenario.shows(.month, of: Month.march2027.first).target == "184")
    }

    @Test(arguments: [(TitleList.commute, "Office commute"), (.sickness, "Sick")])
    mutating func `[SR-076b2c2da5c4/AK-t430] [SR-076b2c2da5c4/AK-ndzg] a title is selected`(
        list: TitleList,
        title: String,
    ) throws {
        phone.select(EventTitle(title), in: list, isSelected: true, at: Self.later)
        mac = try Self.settings(of: mac, receiving: phone)
        #expect(TitleList.allCases.filter { !mac.titles(in: $0).isEmpty } == [list])
        #expect(mac.titles(in: list) == [EventTitle(title)])
    }

    @Test
    mutating func `[SR-076b2c2da5c4/AK-ys8v] a holiday is selected as non-working`() throws {
        let holiday = EventTitle("Good Friday")
        phone.select(holiday, in: .holidays, isSelected: true, at: Self.later)
        #expect(try Self.settings(of: mac, receiving: phone).titles(in: .holidays) == [holiday])
    }

    @Test
    mutating func `[SR-076b2c2da5c4/AK-qq3v] a calendar has its role`() throws {
        let office = CalendarDescription(title: "Office", account: "Cloud")
        phone.assign(.work, to: office, at: Self.later)
        #expect(try Self.settings(of: mac, receiving: phone).assignedCalendars == [office: .work])
    }

    @Test
    mutating func `[SR-076b2c2da5c4/AK-jgjp] a calendar is left out until it is shown again`()
        throws
    {
        let garden = DeviceCalendar(
            id: CalendarID("garden"),
            description: CalendarDescription(title: "Garden", account: "Cloud"),
        )
        let assignment = CalendarAssignment(phone, calendars: [garden])
        phone.leaveOut(garden, true, in: assignment, at: Self.earlier)
        #expect(
            try Self.settings(of: mac, receiving: phone).leftOutCalendars == [garden.description]
        )
        // Both without a connection: the later choice counts.
        mac.leaveOut(garden, false, in: assignment, at: Self.later)
        #expect(try Self.settings(of: mac, receiving: phone).leftOutCalendars.isEmpty)
        #expect(try Self.settings(of: phone, receiving: mac).leftOutCalendars.isEmpty)
    }

    @Test(arguments: [[earlier, later], [later, earlier]])
    mutating func `[SR-48a4cedc4c57/AK-bqsf] a role goes before the choice to leave out`(
        times: [Date]
    ) throws {
        let garden = DeviceCalendar(
            id: CalendarID("garden"),
            description: CalendarDescription(title: "Garden", account: "Cloud"),
        )
        phone.assign(.work, to: garden.description, at: times[0])
        mac.leaveOut(garden, true, in: CalendarAssignment(mac, calendars: [garden]), at: times[1])
        let merged = try Self.settings(of: phone, receiving: mac)
        #expect(try merged == Self.settings(of: mac, receiving: phone))
        let assignment = CalendarAssignment(merged, calendars: [garden])
        #expect(assignment.roles == [garden.id: .work])
        #expect(assignment.leftOut.isEmpty)

        phone = merged
        phone.assign(nil, to: garden, in: assignment, at: Self.later)
        #expect(CalendarAssignment(phone, calendars: [garden]).leftOut.isEmpty)
    }

    @Test
    mutating func `[SR-076b2c2da5c4/AK-btjz] [SR-397a4b8e269a/AK-wyyr] a goal applies`() throws {
        phone.setOnSiteGoal(try #require(OnSiteGoal(percent: 60)), at: Self.later)
        #expect(try Self.settings(of: mac, receiving: phone).onSiteGoal?.percent == 60)
    }

    @Test
    mutating func `[SR-397a4b8e269a/AK-shm1] a later choice of another account applies`() throws {
        try phone.setTarget(.hours(40), from: .january2027, at: Self.earlier)
        phone.setOnSiteGoal(try #require(OnSiteGoal(percent: 60)), at: Self.earlier)
        try mac.setTarget(.hours(32), from: .january2027, at: Self.later)
        phone = try Self.settings(of: phone, receiving: mac)
        #expect(phone.weeklyTargets.byStartMonth == [.january2027: .hours(32)])
        #expect(phone.onSiteGoal?.percent == 60)
    }

    @Test
    mutating func `[SR-397a4b8e269a/AK-p0v1] a later choice of the device stays`() throws {
        try mac.setTarget(.hours(40), from: .january2027, at: Self.earlier)
        try phone.setTarget(.hours(32), from: .january2027, at: Self.later)
        phone = try Self.settings(of: phone, receiving: mac)
        #expect(phone.weeklyTargets.byStartMonth == [.january2027: .hours(32)])
    }
}

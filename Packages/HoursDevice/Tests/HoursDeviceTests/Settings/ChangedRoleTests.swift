import Foundation
import HoursCore
import HoursDevice
import Testing

@MainActor
@Suite("Change the role of a calendar")
struct ChangedRoleTests {
    private let phone = FakeStorage()
    private let computer = FakeStorage()
    private let onPhone: SettingsStore
    private let onComputer: SettingsStore

    init() {
        onPhone = SettingsStore(device: FakeStorage(), account: phone)
        onComputer = SettingsStore(device: FakeStorage(), account: computer)
    }

    /// Returns the calendar “Office” as a device holds it.
    private static func office(in account: String) -> DeviceCalendar {
        DeviceCalendar(
            id: CalendarID(account),
            description: CalendarDescription(title: "Office", account: account),
        )
    }

    @Test
    func `[SR-daa5cb1830db/AK-swnb] a role that has just arrived is taken away as well`() throws {
        let (atHome, inCloud) = (Self.office(in: "Home"), Self.office(in: "Cloud"))
        try onPhone.assign(.work, to: atHome, among: [atHome])
        try onComputer.assign(.work, to: inCloud, among: [inCloud])
        phone.replace(computer)

        try onComputer.assign(nil, to: inCloud, among: [inCloud])
        computer.replace(phone)
        try onPhone.exchange()

        for (store, calendar) in [(onPhone, atHome), (onComputer, inCloud)] {
            let assignment = CalendarAssignment(store.document, calendars: [calendar])
            #expect(assignment.roles.isEmpty)
            #expect(assignment.missing.isEmpty)
        }
    }

    @Test
    func `a role is taken away although the calendars at hand lack the one that has it`() throws {
        let (atHome, inCloud) = (Self.office(in: "Home"), Self.office(in: "Cloud"))
        try onPhone.assign(.work, to: atHome, among: [atHome])
        phone.replace(computer)
        try onComputer.assign(nil, to: inCloud, among: [])
        let assignment = CalendarAssignment(onComputer.document, calendars: [inCloud])
        #expect(assignment.roles.isEmpty)
    }

    @Test
    func `a role stays when an older choice of another device arrives`() throws {
        let office = Self.office(in: "Home")
        try onPhone.change { $0.assign(.vacation, to: office.description, at: .now - 60) }
        try onComputer.assign(.work, to: office, among: [office])
        phone.replace(computer)
        try onComputer.exchange()
        let assignment = CalendarAssignment(onComputer.document, calendars: [office])
        #expect(assignment.roles == [office.id: .work])
    }

    @Test
    func `a role goes to its calendar and to no namesake`() throws {
        let calendars = ["Home", "Club"].map(Self.office)
        try onPhone.assign(.work, to: calendars[0], among: calendars)
        let assignment = CalendarAssignment(onPhone.document, calendars: calendars)
        #expect(assignment.roles == [calendars[0].id: .work])
    }
}

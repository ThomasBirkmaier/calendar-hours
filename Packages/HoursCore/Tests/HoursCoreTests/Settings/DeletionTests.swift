import Foundation
import HoursCore
import Testing

@Suite("Delete all settings")
struct DeletionTests {
    private static let earlier = Date(timeIntervalSince1970: 1_000)
    private static let later = Date(timeIntervalSince1970: 2_000)
    private static let office = CalendarDescription(title: "Office", account: "Home")

    private var phone = SettingsDocument()
    private var mac = SettingsDocument()

    /// Returns whether a deletion leaves nothing of other settings, whichever device merges first.
    private static func ends(_ settings: SettingsDocument, _ deletion: SettingsDocument) -> Bool {
        [deletion.merged(with: settings), settings.merged(with: deletion)]
            .allSatisfy { $0.isEmpty && $0.deleted == deletion.deleted }
    }

    @Test
    mutating func `nothing is left but the time, which the stored form does not hold`() throws {
        phone.assign(.work, to: Self.office, at: Self.earlier)
        #expect(!phone.isEmpty)
        phone.deleteAll(at: Self.later)
        #expect(phone.isEmpty)
        #expect(phone.deleted == 2_000_000)
        #expect(try phone.stored() == SettingsDocument().stored())
    }

    @Test
    mutating func `settings that were only taken back are stored until the deletion`() {
        phone.assign(nil, to: Self.office, at: Self.earlier)
        #expect(!phone.isEmpty)
        phone.deleteAll(at: Self.later)
        #expect(phone.decidedCalendars.isEmpty)
    }

    @Test
    mutating func `a deletion is later than every choice that the device knows`() {
        mac.assign(.work, to: Self.office, at: Self.later)
        phone = phone.merged(with: mac)
        phone.deleteAll(at: Self.earlier)
        #expect(Self.ends(mac, phone))
    }

    @Test
    mutating func `a deletion is later than the last one`() {
        phone.deleteAll(at: Self.later)
        phone.assign(.work, to: Self.office, at: Self.earlier)
        mac = phone
        phone.deleteAll(at: Self.earlier)
        phone.deleteAll(at: Self.earlier)
        #expect(phone.deleted == 2_000_002)
        #expect(Self.ends(mac, phone))
    }

    @Test
    mutating func `a choice from the moment of the deletion goes, the next one stays`() throws {
        phone.deleteAll(at: Self.later)
        mac.assign(.work, to: Self.office, at: Self.later)
        #expect(Self.ends(mac, phone))
        try mac.setTarget(.hours(32), from: .april2027, at: Self.later + 0.001)
        let merged = mac.merged(with: phone)
        #expect(merged.weeklyTargets.byStartMonth == [.april2027: .hours(32)])
        #expect(merged.decidedCalendars.isEmpty)
        #expect(merged.merged(with: merged) == merged)
        #expect(merged == phone.merged(with: mac))
    }

    @Test
    mutating func `[SR-397a4b8e269a/AK-g5hk] older settings of another account go as well`() throws
    {
        try mac.setTarget(.hours(40), from: .january2027, at: Self.earlier)
        phone.deleteAll(at: Self.later)
        #expect(Self.ends(mac, phone))
    }

    @Test
    mutating func `[SR-44d688ae7def/AK-gdt4] a setting of a later version goes as well`() throws {
        let foreign =
            #"{"choice":{"changed":1000,"value":"blue"},"key":{"kind":"color","names":[]}}"#
        mac = try SettingsDocument(stored: Data(#"{"choices":[\#(foreign)]}"#.utf8))
        phone = phone.merged(with: mac)
        #expect(phone.hasUnreadableChoice)
        phone.deleteAll(at: Self.later)
        #expect(!phone.hasUnreadableChoice)
        #expect(Self.ends(mac, phone))
    }

    @Test
    mutating func `[SR-81baf2dad1e5/AK-tr4t] the names of the calendars speak for a role again`() {
        let vacation = DeviceCalendar(
            id: CalendarID("vacation"),
            description: CalendarDescription(title: "Vacation", account: "Home"),
        )
        phone.assign(.vacation, to: vacation.description, at: Self.earlier)
        #expect(phone.suggestedRoles(for: [vacation]).isEmpty)
        phone.deleteAll(at: Self.later)
        #expect(phone.suggestedRoles(for: [vacation]) == [vacation.id: .vacation])
        #expect(phone.assignedCalendars.isEmpty)
    }
}

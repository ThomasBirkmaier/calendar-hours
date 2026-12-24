import Foundation
import HoursCore
import Testing

@Suite("Settings that devices exchange")
struct SettingsDocumentTests {
    private static let earlier = Date(timeIntervalSinceReferenceDate: 0)
    private static let later = Date(timeIntervalSinceReferenceDate: 60)
    private static let calendar = CalendarDescription(title: "Project", account: "Cloud")

    private var phone = SettingsDocument()
    private var mac = SettingsDocument()

    @Test
    func `without a choice nothing is set`() {
        #expect(phone.assignedCalendars.isEmpty)
        #expect(phone.titles(in: .commute).isEmpty)
        #expect(phone.weeklyTargets == WeeklyTargets())
    }

    @Test
    mutating func `of two changes to the same target the later one applies`() throws {
        try phone.setTarget(.hours(32), from: .april2027, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.later)
        let day = Month.april2027.first
        #expect(phone.merged(with: mac).weeklyTargets.target(on: day) == .hours(30))
        #expect(mac.merged(with: phone).weeklyTargets.target(on: day) == .hours(30))
    }

    @Test
    mutating func `changes to different settings all survive`() throws {
        phone.select(EventTitle("Commute"), in: .commute, isSelected: true, at: Self.later)
        phone.select(EventTitle("Sick"), in: .sickness, isSelected: true, at: Self.later)
        mac.select(EventTitle("Way home"), in: .commute, isSelected: true, at: Self.earlier)
        mac.assign(.work, to: Self.calendar, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.earlier)

        let merged = phone.merged(with: mac)
        #expect(merged == mac.merged(with: phone))
        #expect(merged.titles(in: .commute) == [EventTitle("Commute"), EventTitle("Way home")])
        #expect(merged.titles(in: .sickness) == [EventTitle("Sick")])
        #expect(merged.assignedCalendars == [Self.calendar: .work])
        #expect(merged.weeklyTargets.byStartMonth == [.april2027: .hours(30)])
    }

    @Test
    mutating func `a later removal wins over an earlier choice`() throws {
        phone.select(EventTitle("Commute"), in: .commute, isSelected: true, at: Self.earlier)
        phone.assign(.work, to: Self.calendar, at: Self.earlier)
        try phone.setTarget(.hours(30), from: .april2027, at: Self.earlier)
        mac.select(EventTitle("Commute"), in: .commute, isSelected: false, at: Self.later)
        mac.assign(nil, to: Self.calendar, at: Self.later)
        mac.removeTarget(from: .april2027, at: Self.later)

        let merged = phone.merged(with: mac)
        #expect(merged.titles(in: .commute).isEmpty)
        #expect(merged.assignedCalendars.isEmpty)
        #expect(merged.weeklyTargets == WeeklyTargets())
    }

    @Test
    mutating func `two changes from the same moment give the same result on both devices`() throws {
        try phone.setTarget(.hours(32), from: .april2027, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.earlier)
        #expect(phone.merged(with: mac) == mac.merged(with: phone))
    }

    @Test
    mutating func `a target beyond the limits is refused`() {
        #expect(throws: WeeklyTargetError.outsideAllowedRange) {
            try phone.setTarget(.hours(169), from: .april2027, at: Self.earlier)
        }
        #expect(phone == SettingsDocument())
    }

    @Test
    mutating func `a stored document reads back the same`() throws {
        phone.select(EventTitle("Commute"), in: .commute, isSelected: true, at: Self.earlier)
        phone.assign(.vacation, to: Self.calendar, at: Self.earlier)
        try phone.setTarget(.seconds(135_000), from: .april2027, at: Self.earlier)
        let stored = try JSONEncoder().encode(phone)
        #expect(try JSONDecoder().decode(SettingsDocument.self, from: stored) == phone)
    }
}

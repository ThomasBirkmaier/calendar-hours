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
        #expect(TitleList.allCases.allSatisfy { phone.titles(in: $0).isEmpty })
        #expect(phone.weeklyTargets.byStartMonth.isEmpty)
    }

    @Test
    mutating func `[SR-1f4741d87a6b/AK-f1mc] of two changes to a target the later one applies`()
        throws
    {
        try phone.setTarget(.hours(32), from: .april2027, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.later)
        let day = Month.april2027.first
        #expect(phone.merged(with: mac).weeklyTargets.target(on: day) == .hours(30))
        #expect(mac.merged(with: phone).weeklyTargets.target(on: day) == .hours(30))
    }

    @Test
    mutating func `[SR-1f4741d87a6b/AK-mdcq] roles from two devices both apply`() {
        let car = CalendarDescription(title: "Car", account: "Cloud")
        phone.assign(.commute, to: Self.calendar, at: Self.earlier)
        mac.assign(.commute, to: car, at: Self.later)
        let merged = phone.merged(with: mac)
        #expect(merged == mac.merged(with: phone))
        #expect(merged.assignedCalendars == [Self.calendar: .commute, car: .commute])
    }

    @Test
    mutating func `changes to different settings all survive`() throws {
        phone.select(EventTitle("Ill"), in: .sickness, isSelected: true, at: Self.later)
        phone.select(EventTitle("Sick"), in: .sickness, isSelected: true, at: Self.later)
        mac.select(EventTitle("New Year"), in: .holidays, isSelected: true, at: Self.earlier)
        mac.assign(.work, to: Self.calendar, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.earlier)

        let merged = phone.merged(with: mac)
        #expect(merged == mac.merged(with: phone))
        #expect(merged.titles(in: .sickness) == [EventTitle("Ill"), EventTitle("Sick")])
        #expect(merged.titles(in: .holidays) == [EventTitle("New Year")])
        #expect(merged.assignedCalendars == [Self.calendar: .work])
        #expect(merged.weeklyTargets.byStartMonth == [.april2027: .hours(30)])
    }

    @Test
    mutating func `a later removal wins over an earlier choice`() throws {
        phone.select(EventTitle("Sick"), in: .sickness, isSelected: true, at: Self.earlier)
        phone.assign(.work, to: Self.calendar, at: Self.earlier)
        try phone.setTarget(.hours(30), from: .april2027, at: Self.earlier)
        mac.select(EventTitle("Sick"), in: .sickness, isSelected: false, at: Self.later)
        mac.assign(nil, to: Self.calendar, at: Self.later)
        mac.removeTarget(from: .april2027, at: Self.later)

        let merged = phone.merged(with: mac)
        #expect(merged.titles(in: .sickness).isEmpty)
        #expect(merged.assignedCalendars.isEmpty)
        #expect(merged.weeklyTargets.byStartMonth.isEmpty)
    }

    @Test
    mutating func `two changes from the same moment give the same result on both devices`() throws {
        try phone.setTarget(.hours(32), from: .april2027, at: Self.earlier)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.earlier)
        phone.assign(.work, to: Self.calendar, at: Self.earlier)
        mac.assign(nil, to: Self.calendar, at: Self.earlier)
        phone.select(EventTitle(""), in: .sickness, isSelected: true, at: Self.earlier)
        mac.select(EventTitle(""), in: .sickness, isSelected: false, at: Self.earlier)
        #expect(phone.merged(with: mac) == mac.merged(with: phone))
    }

    @Test
    mutating func `a choice is later than the one it replaces although the clock is behind`() throws
    {
        try phone.setTarget(.hours(32), from: .april2027, at: Self.later)
        mac = mac.merged(with: phone)
        try mac.setTarget(.hours(30), from: .april2027, at: Self.earlier)
        #expect(phone.merged(with: mac).weeklyTargets.byStartMonth == [.april2027: .hours(30)])
    }

    @Test(arguments: [-1, 169])
    mutating func `a target beyond the limits is refused`(hours: Int) {
        #expect(throws: WeeklyTargetError.notAllowed) {
            try phone.setTarget(.hours(hours), from: .april2027, at: Self.earlier)
        }
        #expect(phone == SettingsDocument())
    }

    @Test
    mutating func `a selected title is found however it is written`() {
        let title = EventTitle("Weißer Sonntag")
        phone.select(title, in: .holidays, isSelected: true, at: Self.earlier)
        #expect(phone.titles(in: .holidays) == [title])
        #expect(phone.titles(in: .sickness).isEmpty)
        phone.select(
            EventTitle(" WEISSER SONNTAG"),
            in: .holidays,
            isSelected: false,
            at: Self.later,
        )
        #expect(phone.titles(in: .holidays).isEmpty)
    }
}

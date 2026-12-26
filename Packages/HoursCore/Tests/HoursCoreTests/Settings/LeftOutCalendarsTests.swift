import Foundation
import HoursCore
import Testing

@Suite("Calendars that the user has left out")
struct LeftOutCalendarsTests {
    private static let home = device("Garden", in: "Home")
    private static let cloud = device("Garden", in: "Cloud")
    private static let club = device("Garden", in: "Club")
    private static let school = device("Garden", in: "School")

    private var settings = SettingsDocument()

    private static func device(_ title: String, in account: String) -> DeviceCalendar {
        DeviceCalendar(
            id: CalendarID("\(account)/\(title)"),
            description: CalendarDescription(title: title, account: account),
        )
    }

    @Test
    func `without a choice every calendar is shown`() {
        #expect(leftOut(among: Self.home, Self.club).isEmpty)
        #expect(settings.leftOutCalendars.isEmpty)
    }

    @Test
    mutating func `a calendar is left out and shown again`() {
        leaveOut(Self.home, among: Self.home, Self.club)
        #expect(leftOut(among: Self.home, Self.club) == [Self.home.id])
        #expect(settings.leftOutCalendars == [Self.home.description])
        leaveOut(Self.home, among: Self.home, Self.club, isLeftOut: false)
        #expect(leftOut(among: Self.home, Self.club).isEmpty)
        #expect(settings.leftOutCalendars.isEmpty)
        // No version of the app has a value for a calendar that is shown.
        #expect(!settings.hasUnreadableChoice)
    }

    @Test
    mutating func `a calendar with a new title is shown`() {
        leaveOut(Self.home, among: Self.home)
        #expect(leftOut(among: Self.device("Allotment", in: "Home")).isEmpty)
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-cpyd] the account does not matter for a single one`() {
        leaveOut(Self.home, among: Self.home)
        #expect(leftOut(among: Self.cloud) == [Self.cloud.id])
    }

    @Test
    mutating func `with the account on the device only the calendar in it is left out`() {
        leaveOut(Self.home, among: Self.home)
        #expect(leftOut(among: Self.home, Self.club) == [Self.home.id])
        #expect(leftOut(among: Self.club, Self.device("Trips", in: "Home")).isEmpty)
    }

    @Test
    mutating func `of two calendars in other accounts none is left out`() {
        leaveOut(Self.home, among: Self.home)
        #expect(leftOut(among: Self.club, Self.school).isEmpty)
        #expect(assignment(among: Self.club, Self.school).missing.isEmpty)
    }

    @Test
    mutating func `choices for several other accounts count only when they agree`() {
        leaveOut(Self.home, among: Self.home)
        leaveOut(Self.club, among: Self.club, Self.home)
        #expect(leftOut(among: Self.cloud) == [Self.cloud.id])
        leaveOut(Self.club, among: Self.club, Self.home, isLeftOut: false)
        #expect(leftOut(among: Self.cloud).isEmpty)
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-x05f] a role reaches no namesake in another account`() {
        leaveOut(Self.home, among: Self.home, Self.club)
        #expect(leftOut(among: Self.club) == [Self.club.id])
        settings.assign(.work, to: Self.club, in: assignment(among: Self.club), at: .now)
        for calendars in [[Self.home, Self.club], [Self.club]] {
            let assignment = CalendarAssignment(settings, calendars: calendars)
            #expect(assignment.roles == [Self.club.id: .work])
            #expect(assignment.leftOut.isEmpty)
        }
    }

    @Test
    mutating func `[SR-daa5cb1830db/AK-rx77] a choice of its own comes before one of a namesake`() {
        leaveOut(Self.home, among: Self.home, Self.club)
        leaveOut(Self.club, among: Self.club, isLeftOut: false)
        #expect(leftOut(among: Self.home, Self.club).isEmpty)
        leaveOut(Self.home, among: Self.home, Self.club)
        #expect(leftOut(among: Self.home, Self.club) == [Self.home.id])
        #expect(leftOut(among: Self.club).isEmpty)
    }

    @Test
    mutating func `a calendar stays left out although a namesake is shown again`() {
        leaveOut(Self.club, among: Self.club)
        leaveOut(Self.home, among: Self.home, Self.club)
        leaveOut(Self.home, among: Self.home, Self.club, isLeftOut: false)
        #expect(leftOut(among: Self.club) == [Self.club.id])
        #expect(leftOut(among: Self.home, Self.club) == [Self.club.id])
    }

    @Test
    mutating func `a calendar in an account with two names follows the later choice on both`() {
        for isLeftOut in [true, false, true] {
            leaveOut(Self.home, among: Self.home, isLeftOut: !isLeftOut)
            leaveOut(Self.cloud, among: Self.cloud, isLeftOut: isLeftOut)
            #expect(leftOut(among: Self.home) == (isLeftOut ? [Self.home.id] : []))
            #expect(leftOut(among: Self.cloud) == (isLeftOut ? [Self.cloud.id] : []))
        }
    }

    @Test
    mutating func `two calendars that nothing tells apart are left out together`() {
        let twin = DeviceCalendar(id: CalendarID("twin"), description: Self.home.description)
        leaveOut(Self.home, among: Self.home, twin, Self.club)
        #expect(leftOut(among: Self.home, twin, Self.club) == [Self.home.id, twin.id])
        leaveOut(twin, among: Self.home, twin, Self.club, isLeftOut: false)
        #expect(leftOut(among: Self.home, twin, Self.club).isEmpty)
    }

    @Test(arguments: [.work, .vacation, nil] as [CalendarRole?])
    mutating func `a role that is given or taken away ends the choice under every name`(
        role: CalendarRole?
    ) {
        leaveOut(Self.home, among: Self.home)
        leaveOut(Self.cloud, among: Self.cloud)
        settings.assign(role, to: Self.cloud, in: assignment(among: Self.cloud), at: .now)
        #expect(settings.leftOutCalendars.isEmpty)
    }

    @Test
    mutating func `a role that a missing calendar loses ends the choice under its name`() {
        settings.assign(.work, to: Self.home.description, at: .now)
        leaveOut(Self.home, among: Self.home)
        #expect(settings.leftOutCalendars == [Self.home.description])
        settings.assign(nil, to: Self.home.description, at: .now)
        #expect(settings.leftOutCalendars.isEmpty)
    }

    @Test
    mutating func `a role leaves no choice about a calendar that nobody has left out`() {
        settings.assign(.work, to: Self.club, in: assignment(among: Self.club), at: .now)
        settings.assign(nil, to: Self.club, in: assignment(among: Self.club), at: .now)
        // Had it shown the calendar, that choice would come before this one.
        leaveOut(Self.home, among: Self.home, Self.club)
        #expect(leftOut(among: Self.club) == [Self.club.id])
    }

    @Test
    mutating func `a calendar that is left out does not end the first start`() {
        leaveOut(Self.home, among: Self.home)
        let work = Self.device("Work", in: "Home")
        #expect(settings.decidedCalendars.isEmpty)
        #expect(settings.suggestedRoles(for: [Self.home, work]) == [work.id: .work])
    }

    private func assignment(among calendars: DeviceCalendar...) -> CalendarAssignment {
        CalendarAssignment(settings, calendars: calendars)
    }

    private func leftOut(among calendars: DeviceCalendar...) -> Set<CalendarID> {
        CalendarAssignment(settings, calendars: calendars).leftOut
    }

    /// Leaves a calendar out on a device with some calendars, or shows it again there.
    private mutating func leaveOut(
        _ calendar: DeviceCalendar,
        among calendars: DeviceCalendar...,
        isLeftOut: Bool = true,
    ) {
        let assignment = CalendarAssignment(settings, calendars: calendars)
        settings.leaveOut(calendar, isLeftOut, in: assignment, at: .now)
    }
}

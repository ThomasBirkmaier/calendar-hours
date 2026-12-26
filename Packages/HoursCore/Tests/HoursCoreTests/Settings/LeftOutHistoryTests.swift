import Foundation
import HoursCore
import Testing

/// Random histories of roles and left-out calendars, made in turn on devices that share everything.
@Suite("Leaving calendars out does no harm on any device")
struct LeftOutHistoryTests {
    private static let histories = 300
    private static let steps = 10
    private static let accounts = ["Home", "Cloud", "Club"]
    private static let roles = [nil, .work, .vacation, .commute] as [CalendarRole?]

    /// Returns the calendars of a device, each with a title in an account.
    private static func calendars(_ names: [(String, String)]) -> [DeviceCalendar] {
        names.enumerated()
            .map { index, name in
                DeviceCalendar(
                    id: CalendarID("\(index)"),
                    description: CalendarDescription(title: name.0, account: name.1),
                )
            }
    }

    /// Returns up to four calendars, also some with the same title and even the same account.
    private static func anyCalendars(_ dice: inout Dice) -> [DeviceCalendar] {
        let count = Int.random(in: 1...4, using: &dice)
        return calendars(
            (1...count)
                .map { _ in
                    (
                        Bool.random(using: &dice) ? "Garden" : "Trips",
                        accounts[.random(in: 0...2, using: &dice)],
                    )
                }
        )
    }

    /// Leaves a calendar out or shows it again.
    private static func leaveOut(
        _ calendar: DeviceCalendar,
        _ isLeftOut: Bool,
        among calendars: [DeviceCalendar],
        in settings: inout SettingsDocument,
    ) {
        let assignment = CalendarAssignment(settings, calendars: calendars)
        settings.leaveOut(calendar, isLeftOut, in: assignment, at: .now)
    }

    /// Gives a calendar a role or takes its role away.
    private static func assign(
        _ role: CalendarRole?,
        to calendar: DeviceCalendar,
        among calendars: [DeviceCalendar],
        in settings: inout SettingsDocument,
    ) {
        let assignment = CalendarAssignment(settings, calendars: calendars)
        settings.assign(role, to: calendar, in: assignment, at: .now)
    }

    @Test
    func `no choice to leave a calendar out changes a role`() throws {
        var dice = Dice(seed: 1)
        for _ in 1...Self.histories {
            let devices = (1...2).map { _ in Self.anyCalendars(&dice) }
            var (settings, rolesOnly) = (SettingsDocument(), SettingsDocument())
            for _ in 1...Self.steps {
                let calendars = devices[.random(in: 0...1, using: &dice)]
                let calendar = try #require(calendars.randomElement(using: &dice))
                if Bool.random(using: &dice) {
                    let role = Self.roles[.random(in: 0...3, using: &dice)]
                    Self.assign(role, to: calendar, among: calendars, in: &settings)
                    Self.assign(role, to: calendar, among: calendars, in: &rolesOnly)
                } else {
                    let isLeftOut = Bool.random(using: &dice)
                    Self.leaveOut(calendar, isLeftOut, among: calendars, in: &settings)
                }
                for all in devices {
                    let assignment = CalendarAssignment(settings, calendars: all)
                    let expected = CalendarAssignment(rolesOnly, calendars: all)
                    #expect(assignment.roles == expected.roles)
                    #expect(assignment.missing == expected.missing)
                    #expect(assignment.leftOut.isDisjoint(with: assignment.roles.keys))
                }
            }
        }
    }

    @Test(arguments: ["Home", "Cloud"])
    func `devices with the same calendars leave out the same ones`(account: String) throws {
        var dice = Dice(seed: 2)
        let devices = ["Home", account]
            .map { Self.calendars([("Garden", $0), ("Trips", $0)]) }
        for _ in 1...Self.histories {
            var settings = SettingsDocument()
            for _ in 1...Self.steps {
                let calendars = devices[.random(in: 0...1, using: &dice)]
                let calendar = try #require(calendars.randomElement(using: &dice))
                if Int.random(in: 1...3, using: &dice) == 1 {
                    let role = Bool.random(using: &dice) ? CalendarRole.work : nil
                    Self.assign(role, to: calendar, among: calendars, in: &settings)
                } else {
                    let isLeftOut = Bool.random(using: &dice)
                    Self.leaveOut(calendar, isLeftOut, among: calendars, in: &settings)
                }
                let leftOut = devices.map { all in
                    let assignment = CalendarAssignment(settings, calendars: all)
                    return all.map { assignment.leftOut.contains($0.id) }
                }
                #expect(leftOut[0] == leftOut[1])
            }
        }
    }
}

import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@Suite("The options of a start")
struct StartOptionsTests {
    private static let arguments = ["app", "-invented", "2027-01-13", "-measure", "YES"]
    /// The day that it is in these tests.
    private static let today = Day.january(20)

    @Test
    func `a build that takes options reads them`() {
        let options = StartOptions(Self.arguments, permit: "YES", today: Self.today)
        #expect(options.inventedDay == .wednesday)
        #expect(options.measures)
    }

    @Test(arguments: [nil, "", "NO"])
    func `every other build ignores them`(permit: String?) {
        let options = StartOptions(Self.arguments, permit: permit, today: Self.today)
        #expect(options.inventedDay == nil)
        #expect(!options.measures)
    }

    @Test
    func `without options the calendars are those of the device`() {
        let options = StartOptions(["app"], permit: "YES", today: Self.today)
        #expect(options.inventedDay == nil)
        #expect(!options.measures)
    }

    @Test(arguments: [
        [], [""], ["today"], ["13.01.2027"], ["20270113"], ["2027-13-01"], ["2027-02-30"],
        ["2027-01"], ["-measure", "YES"],
    ])
    func `a day that cannot be read never leads to the real calendars`(rest: [String]) {
        let options = StartOptions(["app", "-invented"] + rest, permit: "YES", today: Self.today)
        #expect(options.inventedDay == Self.today)
    }

    @Test(arguments: [
        ([], CalendarAccess.granted), (["-access"], .granted), (["-access", "denied"], .denied),
        (["-access", "undecided"], .undecided),
    ])
    func `the invented calendars can be out of reach`(rest: [String], access: CalendarAccess) {
        let options = StartOptions(Self.arguments + rest, permit: "YES", today: Self.today)
        #expect(options.access == access)
    }

    @MainActor
    @Test(arguments: [CalendarAccess.granted, .denied])
    func `an invented start stands on its day and has its access`(access: CalendarAccess) {
        let session = Session.invented(
            on: .wednesday,
            access: access,
            settings: .complete,
            meter: nil,
        )
        #expect(session.screen.today == .wednesday)
        #expect(session.model.moment.access == access && session.facts.access == access)
    }

    @Test(arguments: [
        ([], InventedSettings.complete), (["-settings", "blue"], .complete),
        (["-settings", "empty"], .empty), (["-settings", "missing"], .missing),
    ])
    func `the invented settings can lack something`(
        rest: [String],
        settings: InventedSettings,
    ) throws {
        let options = StartOptions(Self.arguments + rest, permit: "YES", today: Self.today)
        #expect(options.settings == settings)
        let document = try settings.document(today: Self.today)
        let known = InventedSource.settings
        #expect(try (document == known(Self.today)) == (settings == .complete))
        #expect((document == SettingsDocument()) == (settings == .empty))
    }

    @Test
    func `the calendar for the vacation is the only one that is missing`() throws {
        let known = try InventedSource.settings(today: Self.today).assignedCalendars
        let left = try InventedSettings.missing.document(today: Self.today).assignedCalendars
        let vacation = left.filter { $0.value == .vacation }.map(\.key.title)
        #expect(vacation == ["Time off"])
        #expect(left.filter { $0.value != .vacation } == known.filter { $0.value != .vacation })
    }
}

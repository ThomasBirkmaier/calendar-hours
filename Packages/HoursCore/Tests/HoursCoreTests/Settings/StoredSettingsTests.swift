import Foundation
import HoursCore
import Testing

@Suite("The stored form of the settings")
struct StoredSettingsTests {
    /// The settings of a document of the first version of the app, but for the titles of commutes.
    private static let kept = [
        entry("goal", [], changed: 1_000, value: "60"),
        entry("holidays", ["good friday"], changed: 1_000, value: "Good Friday"),
        entry("role", ["Private", "Cloud"], changed: 2_000),
        entry("role", ["Project", "Cloud"], changed: 1_000, value: "work"),
        entry("sickness", ["sick"], changed: 1_000, value: "Sick"),
        entry("target", ["2027", "2"], changed: 2_000),
        entry("target", ["2027", "4"], changed: 1_000, value: "135000"),
    ]

    /// A document as the first version of the app stores it, with a selected title of commutes and
    /// one that was taken back.
    ///
    /// Its form must stay readable.
    private static let firstVersion = document(
        [
            entry("commute", ["office commute"], changed: 1_000, value: "Office commute"),
            entry("commute", ["train"], changed: 2_000),
        ] + kept
    )

    /// Settings that only a later version of the app knows, or that no version writes.
    private static let foreign = document([
        entry("color", [], changed: 1_000, value: "blue"),
        entry("goal", [], changed: 1_000, value: "101"),
        entry("role", ["Project", "Cloud"], changed: 1_000, value: "on call"),
        entry("target", ["2027", "1"], changed: 1_000, value: "many"),
        entry("target", ["2027", "2"], changed: 1_000, value: "-3600"),
        entry("target", ["2027", "13"], changed: 1_000, value: "144000"),
        entry("target", ["99999999999999", "1"], changed: 1_000, value: "144000"),
        entry("target", ["2027"], changed: 1_000, value: "144000"),
        entry("target", ["2027", "4"], changed: 2_000, value: "144000"),
        entry("target", ["2027", "4"], changed: 1_000, value: "135000"),
    ])

    /// A calendar that is left out and one that is shown again.
    private static let leftOut = document([
        entry("other", ["Garden", "Cloud"], changed: 1_000, value: "hidden"),
        entry("other", ["Repairs", "Cloud"], changed: 2_000),
    ])

    /// Returns the stored form of one setting.
    private static func entry(
        _ kind: String,
        _ names: [String],
        changed: Int,
        value: String? = nil,
    ) -> String {
        let choice = [#""changed":\#(changed)"#, value.map { #""value":"\#($0)""# }]
            .compactMap(\.self)
            .joined(separator: ",")
        let list = names.map { "\"\($0)\"" }.joined(separator: ",")
        return #"{"choice":{\#(choice)},"key":{"kind":"\#(kind)","names":[\#(list)]}}"#
    }

    /// Returns the stored form of settings.
    private static func document(_ entries: [String]) -> Data {
        Data(#"{"choices":[\#(entries.joined(separator: ","))]}"#.utf8)
    }

    @Test
    func `[SR-cd6dacd5b31c/AK-qg5f] a document of the first version stays readable`() throws {
        let settings = try SettingsDocument(stored: Self.firstVersion)
        #expect(settings.titles(in: .holidays) == [EventTitle("Good Friday")])
        #expect(settings.titles(in: .sickness) == [EventTitle("Sick")])
        let calendar = CalendarDescription(title: "Project", account: "Cloud")
        #expect(settings.assignedCalendars == [calendar: .work])
        #expect(settings.weeklyTargets.byStartMonth == [.april2027: .seconds(135_000)])
        #expect(settings.onSiteGoal == OnSiteGoal(percent: 60))
        #expect(!settings.hasUnreadableChoice)
    }

    @Test
    func `the form that is written is the form that is read`() throws {
        let settings = try SettingsDocument(stored: Self.document(Self.kept))
        #expect(try settings.stored() == Self.document(Self.kept))
    }

    @Test
    func `titles of commutes are left out, also when an earlier version brings them back`() throws {
        let settings = try SettingsDocument(stored: Self.firstVersion)
        #expect(settings.daysOnSite == nil)
        #expect(try settings.stored() == Self.document(Self.kept))
        let own = try SettingsDocument(stored: Self.document(Self.kept))
        #expect(try own.merged(with: SettingsDocument(stored: Self.firstVersion)) == own)
    }

    @Test
    func `unknown settings do no harm, are kept and can be told`() throws {
        let settings = try SettingsDocument(stored: Self.foreign)
        #expect(settings.weeklyTargets.byStartMonth == [.april2027: .hours(40)])
        #expect(settings.assignedCalendars.isEmpty)
        #expect(settings.onSiteGoal == nil)
        #expect(settings.hasUnreadableChoice)
        let handedOn = SettingsDocument().merged(with: settings)
        #expect(try SettingsDocument(stored: handedOn.stored()) == settings)
    }

    @Test
    func `calendars that are left out stay so and have no role`() throws {
        let settings = try SettingsDocument(stored: Self.leftOut)
        #expect(settings.leftOutCalendars == [.init(title: "Garden", account: "Cloud")])
        #expect(settings.decidedCalendars.isEmpty)
        #expect(!settings.hasUnreadableChoice)
        #expect(try settings.stored() == Self.leftOut)
    }

    @Test
    func `a calendar treated in an unknown way is shown until the person decides`() throws {
        let unknown = Self.document([
            Self.entry("other", ["Garden", "Cloud"], changed: 1_000, value: "faded")
        ])
        var settings = try SettingsDocument(stored: unknown)
        #expect(settings.leftOutCalendars.isEmpty)
        #expect(settings.hasUnreadableChoice)
        #expect(try settings.stored() == unknown)

        let garden = DeviceCalendar(
            id: CalendarID("garden"),
            description: .init(title: "Garden", account: "Cloud"),
        )
        let assignment = CalendarAssignment(settings, calendars: [garden])
        #expect(assignment.leftOut.isEmpty)
        var withRole = settings
        withRole.assign(.work, to: garden, in: assignment, at: .now)
        #expect(!withRole.hasUnreadableChoice)
        settings.leaveOut(garden, true, in: assignment, at: .now)
        #expect(settings.leftOutCalendars == [garden.description])
        #expect(!settings.hasUnreadableChoice)
    }

    @Test
    func `data that is no document is refused`() {
        #expect(throws: DecodingError.self) {
            try SettingsDocument(stored: Data("[]".utf8))
        }
    }
}

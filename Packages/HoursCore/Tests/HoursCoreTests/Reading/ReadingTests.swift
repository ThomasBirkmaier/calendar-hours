import Foundation
import HoursCore
import Testing

@Suite("A reading of a snapshot by the settings")
struct ReadingTests {
    private static let week = Period(.week, containing: .monday)
    private static let vacation = CalendarDescription(title: "Vacation", account: "Home")

    private let store = ChangingStore()
    private let clock = DayClock(timeZone: .current)
    private var settings = SettingsDocument()

    init() throws {
        store.content.add("Review", on: .monday, at(9)..<at(10))
        settings.assign(.work, to: ChangingStore.Content.office.description, at: .now)
        try settings.setTarget(.hours(40), from: .january2027, at: .now)
    }

    private func look() -> Snapshot {
        let days = [Self.week.days, Self.week.advanced(by: 9).days]
        return Snapshot(of: days, clock: clock, at: clock.start(of: .wednesday), in: store)
    }

    private func read() -> Reading {
        Reading(look(), settings: settings)
    }

    @Test
    func `a reading holds its snapshot, the roles, the rules and the sums`() {
        let office = ChangingStore.Content.office.id
        let reading = read()
        #expect(reading.snapshot == look())
        #expect(reading.assignment.roles == [office: .work])
        #expect(reading.rules.roles == [office: .work])
        #expect(reading.evaluation?.summary(of: Self.week)?.actual == .hours(1))
        #expect(reading.evaluation?.summary(of: Self.week)?.target == .hours(40))
        #expect(reading.cause == nil)
    }

    @Test
    func `both ranges of the snapshot are evaluated, and no day between them`() {
        let evaluation = read().evaluation
        #expect(evaluation?.summary(of: Self.week.advanced(by: 9))?.actual == .zero)
        #expect(evaluation?.summary(of: Self.week.advanced(by: 1)) == nil)
        #expect(evaluation?.summary(of: Self.week.advanced(by: 8)) == nil)
    }

    @Test(arguments: [
        (CalendarAccess.undecided, Cause.accessUndecided),
        (.denied, .accessDenied),
    ])
    func `without access there is a cause and no evaluation`(
        access: CalendarAccess,
        cause: Cause,
    ) {
        store.content.access = access
        #expect(read().cause == cause)
        #expect(read().evaluation == nil)
    }

    @Test
    mutating func `another setting changes the reading of the same snapshot`() {
        let snapshot = look()
        settings.assign(nil, to: ChangingStore.Content.office.description, at: .now)
        let changed = Reading(snapshot, settings: settings)
        #expect(changed.cause == .noWorkCalendar)
        #expect(changed.evaluation?.summary(of: Self.week)?.actual == nil)
    }

    @Test
    func `the open choice of a work calendar comes before a missing calendar`() {
        var open = SettingsDocument()
        open.assign(.vacation, to: Self.vacation, at: .now)
        let reading = Reading(look(), settings: open)
        #expect(reading.assignment.missing == [Self.vacation: .vacation])
        #expect(reading.cause == .noWorkCalendar)
    }

    @Test
    mutating func `a missing calendar is named, and hours that do not need it stay`() {
        settings.assign(.vacation, to: Self.vacation, at: .now)
        let reading = read()
        #expect(reading.cause == .missingCalendars([Self.vacation: .vacation]))
        #expect(reading.evaluation?.summary(of: Self.week)?.actual == .hours(1))
        #expect(reading.evaluation?.summary(of: Self.week)?.target == nil)
    }

    @Test
    func `calendars that change during both looks lead to no hours instead of too few`() {
        for question in 1...20 {
            store.changes[question] = { $0.renumber() }
        }
        let office = ChangingStore.Content.office.description
        let reading = read()
        #expect(reading.cause == .missingCalendars([office: .work]))
        #expect(reading.evaluation?.summary(of: Self.week)?.actual == nil)
    }

    @Test
    func `a reading tells when a later version stored a setting`() throws {
        let key = #"{"kind":"color","names":[]}"#
        let choice = #"{"choice":{"changed":1,"value":"blue"},"key":\#(key)}"#
        let later = try SettingsDocument(stored: Data(#"{"choices":[\#(choice)]}"#.utf8))
        #expect(!read().needsUpdate)
        #expect(Reading(look(), settings: settings.merged(with: later)).needsUpdate)
    }
}

import Foundation
import HoursCore
import HoursDevice
import Testing

@Suite("Read the calendars", .timeLimit(.minutes(1)))
struct HoursReaderTests {
    private static let vacation = CalendarDescription(title: "Vacation", account: "Home")

    private let source = FakeSource()

    private func read(_ settings: SettingsDocument, from source: FakeSource) async -> Reading {
        await HoursReader(source)
            .read(
                Period.week.days,
                settings: settings,
                timeZone: .current,
                at: DayClock.current.time(on: .wednesday, 8),
            )
    }

    @Test
    func `a reading holds the evaluation, the calendars and the day`() async {
        await source.addEvent()
        let reading = await read(FakeSource.settings(), from: source)
        #expect(reading.cause == nil)
        #expect(reading.evaluation?.summary(of: .week)?.actual == .seconds(3_600))
        #expect(reading.events.map(\.title) == [EventTitle("Review")])
        #expect(reading.calendars == [FakeSource.work])
        #expect(reading.assignment.roles == [FakeSource.work.id: .work])
        #expect(reading.rules.roles == [FakeSource.work.id: .work])
        #expect(reading.today == .wednesday)
    }

    @Test(arguments: [
        (CalendarAccess.undecided, Reading.Cause.accessUndecided),
        (.denied, .accessDenied),
    ])
    func `without access there is a cause and no evaluation`(
        access: CalendarAccess,
        cause: Reading.Cause,
    ) async {
        let closed = FakeSource(access: access)
        await closed.addEvent()
        let reading = await read(FakeSource.settings(), from: closed)
        #expect(reading.cause == cause)
        #expect(reading.events.isEmpty)
        #expect(reading.evaluation == nil)
    }

    @Test
    func `a reading tells when a later version stored a setting`() async throws {
        let key = #"{"kind":"color","names":[]}"#
        let choice = #"{"choice":{"changed":1,"value":"blue"},"key":\#(key)}"#
        let later = try SettingsDocument(stored: Data(#"{"choices":[\#(choice)]}"#.utf8))
        let ours = FakeSource.settings()
        #expect(await !read(ours, from: source).needsUpdate)
        #expect(await read(ours.merged(with: later), from: source).needsUpdate)
    }

    @Test
    func `an access that ends during the reading leaves no zero hours`() async throws {
        await source.hold()
        async let reading = read(FakeSource.settings(), from: source)
        try await source.untilRead()
        await source.change(access: .denied)
        await source.release()
        #expect(await reading.cause == .accessDenied)
        #expect(await reading.evaluation == nil)
    }

    @Test
    func `the open choice of a work calendar comes before a missing calendar`() async {
        var settings = SettingsDocument()
        settings.assign(.vacation, to: Self.vacation, at: .now)
        let reading = await read(settings, from: source)
        #expect(reading.assignment.missing == [Self.vacation: .vacation])
        #expect(reading.cause == .noWorkCalendar)
    }

    @Test
    func `without a work calendar the cause is the open choice`() async {
        let reading = await read(SettingsDocument(), from: source)
        #expect(reading.cause == .noWorkCalendar)
        #expect(reading.evaluation?.summary(of: .week)?.actual == nil)
    }

    @Test
    func `[SR-fa15447615b1/AK-s0xb] a missing work calendar is named, without a number`()
        async throws
    {
        var settings = FakeSource.settings()
        try settings.setTarget(.seconds(144_000), from: .january2027, at: .now)
        let reading = await read(settings, from: FakeSource(calendars: []))
        #expect(reading.cause == .missingCalendars([FakeSource.work.description: .work]))
        let week = try #require(reading.evaluation?.summary(of: .week))
        #expect(week.actual == nil)
        #expect(week.target == nil)
        #expect(week.attendance == nil)
        #expect(week.otherCalendars.isEmpty)
    }

    @Test
    func `a missing calendar is named, and hours that do not need it stay`() async {
        var settings = FakeSource.settings()
        settings.assign(.vacation, to: Self.vacation, at: .now)
        await source.addEvent()
        let reading = await read(settings, from: source)
        #expect(reading.cause == .missingCalendars([Self.vacation: .vacation]))
        #expect(reading.evaluation?.summary(of: .week)?.actual == .seconds(3_600))
        #expect(reading.evaluation?.summary(of: .week)?.target == nil)
    }

    @Test
    @MainActor
    func `the calendars are not read on the main actor`() async {
        let threads = ThreadSource()
        _ = await HoursReader(threads)
            .read(Period.week.days, settings: SettingsDocument(), timeZone: .current, at: .now)
        #expect(threads.wereOnMainThread == [false])
    }
}

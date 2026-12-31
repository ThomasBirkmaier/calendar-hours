import Foundation
import HoursCore
import HoursDevice
import Synchronization
import Testing

@MainActor
@Suite("What leads to a new reading", .timeLimit(.minutes(1)))
struct HoursModelTests {
    private let followed: FollowedModel

    init() throws {
        followed = try FollowedModel()
    }

    @Test
    func `the first reading comes without a change`() async {
        #expect(followed.model.reading == nil)
        await followed.untilReading()
        #expect(followed.model.reading?.cause == nil)
        #expect(followed.hours == .zero)
    }

    @Test
    func `a change of the calendars`() async {
        await followed.untilReading()
        await followed.source.addEvent()
        await followed.untilReading { _ in followed.hours == .seconds(3_600) }
        #expect(followed.hours == .seconds(3_600))
    }

    @Test
    func `a change of the settings`() async throws {
        await followed.untilReading { $0.cause == nil }
        try followed.settings.change { settings in
            settings.assign(nil, to: FakeStore.work.description, at: .now)
        }
        await followed.untilReading { $0.cause != nil }
        #expect(followed.model.reading?.cause == .noWorkCalendar)
    }

    @Test
    func `settings that nobody has confirmed yet`() async {
        await followed.untilReading { $0.cause == nil }
        followed.model.proposal = SettingsDocument()
        await followed.untilReading { $0.cause != nil }
        #expect(followed.model.reading?.cause == .noWorkCalendar)
        followed.model.proposal = nil
        await followed.untilReading { $0.cause == nil }
        #expect(followed.settings.document == followed.model.document)
    }

    @Test
    func `the first reading brings the colours of the calendars`() async {
        #expect(followed.model.colors.isEmpty)
        await followed.untilReading()
        #expect(followed.model.colors == [FakeStore.work.id: FakeSource.color])
    }

    @Test
    func `each look says what the calendars hold`() async {
        #expect(followed.model.use == nil)
        await followed.untilReading()
        #expect(followed.model.use == followed.model.reading.map { CalendarUse($0.snapshot) })
        await followed.source.addEvent()
        await followed.untilReading { !$0.snapshot.events.isEmpty }
        #expect(followed.model.use == followed.model.reading.map { CalendarUse($0.snapshot) })
    }

    @Test
    func `a granted access`() async throws {
        await followed.source.change(access: .undecided)
        await followed.untilReading { $0.cause == .accessUndecided }
        #expect(followed.model.reading?.evaluation == nil)
        #expect(followed.model.colors.isEmpty)
        try await followed.model.requestAccess()
        await followed.untilReading { $0.cause == nil }
        #expect(followed.hours == .zero)
        #expect(followed.model.colors == [FakeStore.work.id: FakeSource.color])
    }

    @Test
    func `another period`() async {
        let period = Period(.year, containing: Day(1, in: Month(1, of: 2_030)))
        await followed.untilReading()
        followed.model.period = period
        await followed.untilReading { $0.evaluation?.summary(of: period) != nil }
        #expect(followed.model.reading?.evaluation?.summary(of: period) != nil)
    }

    @Test
    func `the titles of today are on offer while another year is on display`() async throws {
        let period = Period(.year, containing: Day(1, in: Month(1, of: 2_030)))
        await followed.source.addSickDay()
        followed.model.period = period
        await followed.untilReading { $0.evaluation?.summary(of: period) != nil }
        let reading = try #require(followed.model.reading)
        let options = TitleOption.options(
            for: .sickness,
            in: reading.snapshot.events,
            rules: reading.rules,
        )
        #expect(options.map(\.title) == [EventTitle("Sick")])
    }

    @Test
    func `a new day`() async throws {
        let reads = try await followed.untilSilence()
        followed.center.post(name: .NSCalendarDayChanged, object: nil)
        #expect(try await followed.untilSilence(after: reads) == reads + 1)
    }

    @Test
    func `a new year, with which the next one is read as well`() async throws {
        let newYear = Day(1, in: Month(1, of: 2_028))
        let time = Mutex(DayClock.berlin.time(on: newYear.advanced(by: -1), 23, 59))
        let late = try FollowedModel(timeZone: { .berlin }, now: { time.withLock(\.self) })
        await late.untilReading()
        time.withLock { $0 += 60 }
        late.center.post(name: .NSCalendarDayChanged, object: nil)
        let days = Period.week.daysToRead(today: newYear)
        await late.untilReading { $0.snapshot.days == days }
        #expect(late.model.reading?.snapshot.days == days)
    }

    @Test
    func `[SR-711d4f855784/AK-s9w2] another time zone, in which the days are counted then`()
        async throws
    {
        let zone = TravellingZone(.berlin)
        let travelling = try FollowedModel { zone.current }
        await travelling.untilReading()
        #expect(travelling.model.reading?.snapshot.clock == .berlin)
        zone.move(to: .gmt)
        travelling.center.post(name: .NSSystemTimeZoneDidChange, object: nil)
        await travelling.untilReading { $0.snapshot.clock != .berlin }
        #expect(travelling.model.reading?.snapshot.clock == DayClock(timeZone: .gmt))
    }
}

import Foundation
import HoursCore
import HoursDevice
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
            settings.assign(nil, to: FakeSource.work.description, at: .now)
        }
        await followed.untilReading { $0.cause != nil }
        #expect(followed.model.reading?.cause == .noWorkCalendar)
    }

    @Test
    func `a granted access`() async throws {
        await followed.source.change(access: .undecided)
        await followed.untilReading { $0.cause == .accessUndecided }
        #expect(followed.model.reading?.evaluation == nil)
        try await followed.model.requestAccess()
        await followed.untilReading { $0.cause == nil }
        #expect(followed.hours == .zero)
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
    func `a new day`() async throws {
        let reads = try await followed.untilSilence()
        followed.center.post(name: .NSCalendarDayChanged, object: nil)
        #expect(try await followed.untilSilence(after: reads) == reads + 1)
    }

    @Test
    func `another time zone, in which the days are counted then`() async throws {
        let zone = TravellingZone(.berlin)
        let travelling = try FollowedModel { zone.current }
        await travelling.untilReading()
        #expect(travelling.model.reading?.clock == .berlin)
        zone.move(to: .gmt)
        travelling.center.post(name: .NSSystemTimeZoneDidChange, object: nil)
        await travelling.untilReading { $0.clock != .berlin }
        #expect(travelling.model.reading?.clock == DayClock(timeZone: .gmt))
    }
}

import Foundation
import HoursCore
import HoursDevice
import Synchronization
import Testing

@MainActor
@Suite("What the model knows before the calendars answer", .timeLimit(.minutes(1)))
struct HoursModelMomentTests {
    @Test
    func `the moment is there before the first reading`() throws {
        let followed = try FollowedModel()
        #expect(followed.model.reading == nil)
        #expect(followed.model.moment.today == .wednesday)
        #expect(followed.model.moment.clock == .current)
        #expect(followed.model.moment.access == .granted)
    }

    @Test
    func `an access that ends is known while the calendars are still being read`() async throws {
        let followed = try FollowedModel()
        try await followed.untilSilence()
        await followed.source.hold()
        await followed.source.change(access: .denied)
        await followed.untilMoment { $0.access == .denied }
        let old = try #require(followed.model.reading)
        #expect(old.cause == nil)
        #expect(!followed.model.moment.confirms(old))

        await followed.source.release()
        await followed.untilReading { $0.cause == .accessDenied }
        #expect(followed.model.reading.map(followed.model.moment.confirms) == true)
    }

    @Test(arguments: [(CalendarAccess.granted, CalendarAccess.denied), (.undecided, .granted)])
    func `an access that changes without a report is known after one more look`(
        before: CalendarAccess,
        after: CalendarAccess,
    ) async throws {
        let followed = try FollowedModel()
        await followed.source.change(access: before)
        let reads = try await followed.untilSilence()
        await followed.source.changeSilently(access: after)
        followed.model.refresh()
        #expect(try await followed.untilSilence(after: reads) == reads + 2)
        #expect(followed.model.moment.access == after)
        #expect(followed.model.reading.map(followed.model.moment.confirms) == true)
    }

    @Test
    func `a model that is cancelled during a look keeps its moment`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        await followed.source.hold()
        await followed.source.changeSilently(access: .denied)
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        followed.cancel()
        await followed.source.release()
        await followed.untilEnd()
        #expect(followed.model.moment.access == .granted)
    }

    @Test
    func `another time zone is known while the calendars are still being read`() async throws {
        let zone = TravellingZone(.berlin)
        let followed = try FollowedModel { zone.current }
        try await followed.untilSilence()
        await followed.source.hold()
        zone.move(to: .gmt)
        followed.center.post(name: .NSSystemTimeZoneDidChange, object: nil)
        await followed.untilMoment { $0.clock != .berlin }
        let old = try #require(followed.model.reading)
        #expect(old.snapshot.clock == .berlin)
        #expect(!followed.model.moment.confirms(old))
        await followed.source.release()
    }

    @Test
    func `[SR-f782e2/AK-qccx] the time goes on with each minute, and nothing is read`() async throws
    {
        let (minute, start) = (DayClock.current.time(on: .wednesday, 8, 1), Date.now)
        // It is a second and a half before this minute.
        let followed = try FollowedModel(
            timeZone: { .current },
            now: { minute - 1.5 + Date.now.timeIntervalSince(start) },
        )
        #expect(followed.model.time < minute)
        let reads = try await followed.untilSilence()
        for await time in Observations({ followed.model.time }) where time >= minute { break }
        #expect(
            followed.model.time.timeIntervalSince(minute).truncatingRemainder(dividingBy: 60) == 0
        )
        #expect(await followed.source.reads == reads)
    }

    @Test
    func `the time is right at once when the app comes to the front`() throws {
        let time = Mutex(DayClock.current.time(on: .wednesday, 8))
        let followed = try FollowedModel(timeZone: { .current }, now: { time.withLock(\.self) })
        time.withLock { $0 += 630 }
        followed.model.refresh()
        #expect(followed.model.time == DayClock.current.time(on: .wednesday, 8, 10))
    }

    @Test
    func `midnight changes today, and the figures stay`() async throws {
        let time = Mutex(DayClock.berlin.time(on: .wednesday, 23, 59))
        let followed = try FollowedModel(timeZone: { .berlin }, now: { time.withLock(\.self) })
        try await followed.untilSilence()
        await followed.source.hold()
        time.withLock { $0 += 60 }
        #expect(followed.model.moment.today == .wednesday)
        followed.center.post(name: .NSCalendarDayChanged, object: nil)
        await followed.untilMoment { $0.today != .wednesday }
        #expect(followed.model.moment.today == Day.wednesday.advanced(by: 1))
        #expect(followed.model.reading.map(followed.model.moment.confirms) == true)
        await followed.source.release()
    }
}

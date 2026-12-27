import Foundation
import HoursCore
import HoursDevice
import Testing

@MainActor
@Suite("When the model reads", .timeLimit(.minutes(1)))
struct HoursModelTimingTests {
    @Test
    func `several changes in a short time lead to one reading`() async throws {
        let pause = Duration.milliseconds(300)
        let followed = try FollowedModel(pause: pause)
        let reads = try await followed.untilSilence()
        let start = ContinuousClock.now
        for _ in 1...10 {
            followed.model.refresh()
            try await Task.sleep(for: .milliseconds(5))
        }
        // A busy computer can need more than a pause for them.
        let pauses = Int((ContinuousClock.now - start) / pause)
        let more = try await followed.untilSilence(after: reads) - reads
        #expect((1...1 + pauses).contains(more))
    }

    @Test
    func `the last reading stays until the next one is there`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        let time = try #require(followed.model.reading?.snapshot.time)
        await followed.source.hold()
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        #expect(followed.model.reading?.snapshot.time == time)
        await followed.source.release()
        await followed.untilReading { $0.snapshot.time != time }
        #expect(followed.model.reading?.snapshot.time != time)
    }

    @Test
    func `a change during a reading leads to another one`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        await followed.source.hold()
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        let period = Period(.year, containing: Day(1, in: Month(1, of: 2_030)))
        followed.model.period = period
        await followed.source.release()
        await followed.untilReading { $0.evaluation?.summary(of: period) != nil }
        #expect(followed.model.reading?.evaluation?.summary(of: period) != nil)
    }

    @Test
    func `a change of the settings asks the calendars nothing`() async throws {
        let followed = try FollowedModel()
        await followed.source.addEvent()
        await followed.untilReading { _ in followed.hours == .seconds(3_600) }
        let reads = try await followed.untilSilence()
        let time = followed.model.reading?.snapshot.time
        let target = Duration.seconds(144_000)
        try followed.settings.change { try $0.setTarget(target, from: .january2027, at: .now) }
        await followed.untilReading { $0.evaluation?.summary(of: .week)?.target == target }
        #expect(followed.model.reading?.evaluation?.summary(of: .week)?.target == target)
        #expect(followed.model.reading?.snapshot.time == time)
        #expect(try await followed.untilSilence() == reads)
    }

    @Test
    func `a change of the settings does not wait for the calendars`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        await followed.source.hold()
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        try followed.settings.change { settings in
            settings.assign(nil, to: FakeStore.work.description, at: .now)
        }
        await followed.untilReading { $0.cause == .noWorkCalendar }
        let time = followed.model.reading?.snapshot.time
        await followed.source.release()
        await followed.untilReading { $0.snapshot.time != time }
        #expect(followed.model.reading?.cause == .noWorkCalendar)
    }

    @Test
    func `with two windows an older look never replaces a newer one`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        await followed.source.hold()
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        let other = followed.followAgain()
        await followed.source.addEvent()
        await followed.untilReading { _ in followed.hours == .seconds(3_600) }
        let time = followed.model.reading?.snapshot.time
        await followed.source.release()
        await followed.untilReading { $0.snapshot.time != time }
        #expect(followed.hours == .seconds(3_600))
        other.cancel()
    }

    @Test
    func `the way back to today has its figures with the reading of the other year`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        let time = try #require(followed.model.reading?.snapshot.time)
        await followed.source.hold()
        followed.model.period = Period(.year, containing: Day(1, in: Month(1, of: 2_030)))
        try await followed.source.untilRead(after: reads)
        followed.model.period = .week
        await followed.source.release()
        await followed.untilReading { $0.snapshot.time != time }
        #expect(followed.hours == .zero)
    }

    @Test
    func `a cancelled model reads no more`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        followed.cancel()
        await followed.untilEnd()
        followed.model.refresh()
        try await Task.sleep(for: .milliseconds(200))
        #expect(await followed.source.reads == reads)
    }

    @Test
    func `a model that is cancelled during a reading keeps the last one`() async throws {
        let followed = try FollowedModel()
        let reads = try await followed.untilSilence()
        let time = try #require(followed.model.reading?.snapshot.time)
        await followed.source.hold()
        followed.model.refresh()
        try await followed.source.untilRead(after: reads)
        followed.cancel()
        await followed.source.release()
        await followed.untilEnd()
        #expect(followed.model.reading?.snapshot.time == time)

        await followed.source.hold()
        let next = followed.followAgain()
        try await followed.source.untilRead(after: reads + 1)
        try await Task.sleep(for: .milliseconds(200))
        #expect(followed.model.reading?.snapshot.time == time)
        next.cancel()
        await followed.source.release()
    }

    @Test
    func `the days to read lie around the time that the model is given`() async throws {
        let day = Day(1, in: Month(6, of: 2_030))
        let time = DayClock.berlin.time(on: day, 8)
        let still = try FollowedModel(timeZone: { .berlin }, now: { time })
        await still.untilReading()
        #expect(still.model.reading?.snapshot.days == Period.week.daysToRead(today: day))
    }

    @Test
    func `a look at the calendars leaves the main actor`() async {
        let threads = ThreadSource()
        let settings = SettingsStore(device: InventedStorage(), account: InventedStorage())
        let model = HoursModel(source: threads, settings: settings, period: .week, pause: .zero)
        let following = Task { await model.follow() }
        for await time in Observations({ model.reading?.snapshot.time }) where time != nil { break }
        following.cancel()
        #expect(Set(threads.wereOnMainThread) == [false])
    }
}

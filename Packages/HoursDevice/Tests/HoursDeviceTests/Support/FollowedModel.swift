import Foundation
import HoursCore
import HoursDevice
import Observation

/// A model that follows its calendars, and what a test needs to wait for it.
///
/// Its clock stands still at 08:00 on Wednesday, 13 January 2027.
@MainActor
final class FollowedModel {
    let source = FakeSource()
    let settings: SettingsStore
    let center = NotificationCenter()
    let model: HoursModel

    private let pause: Duration
    private let following: Task<Void, Never>

    /// The actual hours of the week from 11 to 17 January 2027 in the newest reading.
    var hours: Duration? {
        model.reading?.evaluation?.summary(of: .week)?.actual
    }

    init(
        pause: Duration = .milliseconds(20),
        timeZone: @escaping @Sendable () -> TimeZone = { .current },
        now: @escaping @Sendable () -> Date = { DayClock.current.time(on: .wednesday, 8) },
    ) throws {
        self.pause = pause
        let store = SettingsStore(
            device: try InventedStorage(FakeSource.settings()),
            account: InventedStorage(),
        )
        let followed = HoursModel(
            source: source,
            settings: store,
            period: .week,
            now: now,
            timeZone: timeZone,
            center: center,
            pause: pause,
        )
        settings = store
        model = followed
        following = Task { await followed.follow() }
    }

    /// Waits for a reading that fulfils a condition.
    func untilReading(_ condition: @MainActor (Reading) -> Bool = { _ in true }) async {
        for await reading in Observations({ [model] in model.reading?.snapshot.time })
        where reading != nil && model.reading.map(condition) == true {
            return
        }
    }

    /// Waits for a moment that fulfils a condition.
    func untilMoment(_ condition: @MainActor (Moment) -> Bool) async {
        for await moment in Observations({ [model] in model.moment }) where condition(moment) {
            return
        }
    }

    /// Waits until the model has read more often than before and has answered all changes.
    ///
    /// On a busy computer the reading comes some time after the source has been asked.
    ///
    /// - Returns: How often it has read.
    @discardableResult
    func untilSilence(after earlier: Int = 0) async throws -> Int {
        try await source.untilRead(after: earlier)
        var reads = earlier
        while await source.reads != reads {
            reads = await source.reads
            try await Task.sleep(for: .milliseconds(200) + pause * 2)
        }
        let time = await source.lastTime
        await untilReading { $0.snapshot.time >= time }
        return reads
    }

    /// Follows the calendars a second time, like another window that shows the same model.
    func followAgain() -> Task<Void, Never> {
        Task { [model] in await model.follow() }
    }

    func cancel() {
        following.cancel()
    }

    /// Waits until the model follows no more.
    func untilEnd() async {
        await following.value
    }

    deinit {
        following.cancel()
    }
}

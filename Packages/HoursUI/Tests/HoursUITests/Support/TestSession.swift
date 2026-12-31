import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Observation

@testable import HoursUI

/// A session with even calendars on the screen of a large iPhone, whose clock a test turns.
@MainActor
final class TestSession {
    let clock: TestClock
    let session: Session
    /// The settings that this device has stored, and those that it has handed over to iCloud.
    let places: [InventedStorage]

    private let center = NotificationCenter()
    private var following: Task<Void, Never>?
    private var surprise: ((Session) -> Void)?

    /// The week under the cursor, a whole number when one rests there.
    var week: Double { session.screen.pose(at: clock.now).week }
    /// The first and the last day of the week that the screen names.
    var days: ClosedRange<Day> { session.screen.period(.week, at: clock.now).days }
    /// The year that the screen names.
    var year: Period { session.screen.period(.year, at: clock.now) }

    /// Whether anything on the screen is on its way.
    var isMoving: Bool {
        session.screen.pose(at: clock.now) != session.screen.pose(at: clock.now + 0.02)
    }

    /// How high all days on the strip are together.
    var heightOfDays: Double { session.days(at: clock.now).map(\.height).reduce(0, +) }
    /// The hours below the months of a year on the strip, as long as they are seen.
    var hoursOfMonths: [String] { session.hoursOfMonths(at: clock.now) }

    /// Whether the strip would show no week if it was drawn from what the model holds now.
    var isStripEmpty: Bool {
        StripPicture(News(of: session.model).facts, session.formats).isEmpty
    }

    /// Creates a session at rest that reads nothing yet.
    ///
    /// - Parameters:
    ///   - today: The day of the clock.
    ///   - access: Whether the calendars may be read.
    ///   - hasAccount: Whether the device is signed in to an Apple Account.
    ///   - source: Other calendars than the usual ones, or nil.
    ///   - edit: Changes what the person has set, or nil.
    /// - Throws: `EncodingError` when the settings cannot be written.
    init(
        on today: Day = .wednesday,
        access: CalendarAccess = .granted,
        hasAccount: Bool = true,
        source: (any CalendarSource)? = nil,
        _ edit: ((inout SettingsDocument) -> Void)? = nil,
    ) throws {
        let watch = TestClock(today, hour: 9)
        var document = try EvenSource.settings(today: today)
        edit?(&document)
        let (device, account) = (try InventedStorage(document), InventedStorage())
        let settings = SettingsStore(
            device: device,
            account: hasAccount ? account : NoAccount(),
        )
        let model = HoursModel(
            source: source ?? EvenSource(today: today, access: access),
            settings: settings,
            period: Period(.week, containing: today),
            now: { watch.now },
            timeZone: { watch.zone },
            center: center,
            pause: .zero,
        )
        clock = watch
        places = [device, account]
        session = Session(
            model: model,
            settings: settings,
            locale: Locale(identifier: "en_GB"),
            now: { watch.now },
            meter: nil,
        )
        adapt(reducesMotion: false)
        session.comes(toFront: true)
    }

    /// Tells the session how large the screen is.
    func adapt(reducesMotion: Bool) {
        let room = Room(size: Size(width: 440, height: 860))
        session.adapt(to: room, reducesMotion: reducesMotion)
    }

    /// Lets the session read the calendars and waits until the first figures rest.
    func follow() async {
        await follow { $0.hasColumns }
        rest()
        await session.waitForRest()
    }

    /// Lets the session read the calendars and waits until it fulfils a condition.
    func follow(until condition: @escaping @MainActor @Sendable (Session) -> Bool) async {
        following = Task { [session] in await session.follow() }
        await until(condition)
    }

    /// Says that a new day has begun, as the system does.
    func reportNewDay() {
        center.post(name: .NSCalendarDayChanged, object: nil)
    }

    /// Waits until the session fulfils a condition.
    func until(_ condition: @escaping @MainActor @Sendable (Session) -> Bool) async {
        for await isFulfilled in Observations({ [session] in condition(session) })
        where isFulfilled {
            return
        }
    }

    /// Does something once, right before a value of the session changes.
    func beforeChange(of value: (Session) -> some Any, act: @escaping (Session) -> Void) {
        surprise = act
        withObservationTracking {
            _ = value(session)
        } onChange: {
            MainActor.assumeIsolated {
                // The action changes the value itself, which comes here again.
                let action = self.surprise
                self.surprise = nil
                action?(self.session)
            }
        }
    }

    /// Turns the clock on until everything has come to rest.
    func rest() {
        clock.go(on: 9)
    }

    deinit {
        following?.cancel()
    }
}

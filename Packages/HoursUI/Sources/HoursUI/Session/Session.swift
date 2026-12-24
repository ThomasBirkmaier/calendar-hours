import Foundation
import HoursCore
import HoursDevice
import HoursScreen
public import Observation

/// One run of the app: the screen, the calendars and the settings.
///
/// Every touch, every step and every new reading goes through it with the time at which it happens.
/// So views only show what it holds, and nothing else changes the screen.
@MainActor
@Observable
public final class Session {
    /// The state of the screen.
    private(set) var screen: Screen
    /// The marks of all weeks that the newest reading knows.
    private(set) var picture: StripPicture
    /// Whether something is on its way, so that each frame has to be drawn.
    private(set) var isMoving = false
    /// How far the strip is away from the top of the screen once everything rests.
    private(set) var stripTop = 0.0

    /// The calendars and what is read from them.
    let model: HoursModel
    /// How dates are written.
    let dates: DateFormat
    /// Says where the scroll view of the strip comes to rest.
    let landing: StripLanding
    /// Measures the movements, or nil when nobody has asked for it.
    let meter: StripMeter?

    private let settings: SettingsStore
    private let turns = Turns()
    private let now: @Sendable () -> Date
    /// When the screen changed last.
    ///
    /// The first frame after a change can still carry an earlier time.
    private var changed = Date.distantPast
    private var isInFront = false
    private var hasFigures = false

    /// When everything comes to rest after the newest change, or the distant past at rest.
    var restsFrom: Date { screen.restsFrom(at: changed) }

    /// How long something still moves from now on, which is not positive at rest.
    private var secondsToRest: TimeInterval {
        let moment = now()
        return screen.restsFrom(at: moment).timeIntervalSince(moment)
    }

    /// Creates the session at rest in the week of today.
    ///
    /// - Parameters:
    ///   - model: The calendars, which nothing reads before `follow` runs.
    ///   - settings: The settings of the user.
    ///   - locale: The one of the device, which says how dates are written.
    ///   - now: Returns the time that touches and frames go by. It is that of the device even when
    ///     the calendars are invented ones of another day.
    ///   - meter: Measures the movements, or nil when nobody wants to know.
    init(
        model: HoursModel,
        settings: SettingsStore,
        locale: Locale,
        now: @escaping @Sendable () -> Date,
        meter: StripMeter?,
    ) {
        let today = model.moment.today
        let start = Screen(today: today, room: Room(size: Size(width: 0, height: 0)))
        self.model = model
        self.settings = settings
        self.now = now
        self.meter = meter
        screen = start
        dates = DateFormat(locale: locale)
        landing = StripLanding(screen: start, now: now)
        picture = StripPicture([:], today: today, dates: dates)
    }

    /// Returns the moment that a frame shows.
    func moment(ofFrame time: Date) -> Date {
        // At rest, the time of the last frame stands still, and it can lie before the end.
        max(changed, isMoving ? time : restsFrom)
    }

    /// Changes the screen now, or right after a change that is not yet complete.
    func change(_ edit: @escaping (inout Screen, Date) -> Void) {
        let moment = now()
        turns.take { self.change(at: moment, edit) }
    }

    private func change(at moment: Date, _ edit: (inout Screen, Date) -> Void) {
        var next = screen
        edit(&next, moment)
        guard next != screen else { return }
        changed = moment
        screen = next
        let end = next.restsFrom(at: moment)
        isMoving = end > moment
        landing.follow(next)
        let heights = next.room.heights(next.pose(at: max(end, moment)))
        if stripTop != heights.strip { stripTop = heights.strip }
        let period = Period(next.place.unit, containing: next.place.day)
        if model.period != period { model.period = period }
    }

    /// Waits until everything has come to rest and lets the frames stop.
    func waitForRest() async {
        while isMoving {
            let seconds = secondsToRest
            if seconds <= 0 {
                turns.take { self.isMoving = self.secondsToRest > 0 }
            } else if (try? await Task.sleep(for: .seconds(seconds))) == nil {
                return
            }
        }
    }

    /// Notes whether the person uses the app now.
    ///
    /// The system may not have reported a change while the app was suspended, so everything is
    /// looked at anew when the app comes to the front. When it leaves, no finger holds anything any
    /// more, because the system tells its end only once it is lifted, if at all.
    func comes(toFront isInFront: Bool) {
        self.isInFront = isInFront
        guard isInFront else {
            pinch(.lost)
            drag(.lost)
            return
        }
        model.refresh()
        change { $0.comeBack(on: self.model.moment.today, at: $1) }
        exchangeSettings()
    }

    /// Keeps everything up to date until the task is cancelled.
    public func follow() async {
        await withDiscardingTaskGroup { group in
            group.addTask { await self.model.follow() }
            group.addTask { await self.followSettings() }
            for await news in Observations({ News(of: self.model) }) { take(news) }
        }
    }

    /// Takes over the day and the figures.
    private func take(_ news: News) {
        change { screen, moment in
            guard news.moment.today != screen.today else { return }
            if self.isInFront {
                screen.today = news.moment.today
            } else {
                // The day of the last use is over.
                screen.comeBack(on: news.moment.today, at: moment)
            }
        }
        let columns = news.columns
        picture = StripPicture(columns, today: news.moment.today, dates: dates)
        guard !columns.isEmpty else { return }
        // The first figures are there at once, and later ones go to their new heights.
        change { $0.fit(self.picture, at: self.hasFigures ? $1 : .distantPast) }
        hasFigures = true
    }

    private func followSettings() async {
        do { try await settings.follow() } catch { Self.report(error) }
    }

    private func exchangeSettings() {
        do { try settings.exchange() } catch { Self.report(error) }
    }

    deinit {
        // Nothing has to be given back.
    }
}

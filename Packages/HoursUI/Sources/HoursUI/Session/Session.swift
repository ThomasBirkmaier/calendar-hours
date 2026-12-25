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
    /// What is known of the calendars.
    private(set) var facts: Facts
    /// The strip with all weeks that the newest reading knows.
    private(set) var picture: StripPicture
    /// The week above the strip, which is made from it.
    private(set) var weekPicture: WeekPicture
    /// Whether something is on its way, so that each frame has to be drawn.
    private(set) var isMoving = false
    /// What has hold of the strip.
    var hold = Hold()
    /// How often the picture has jumped, because the person wants less motion.
    ///
    /// The view crosses from the old picture to the new one each time.
    private(set) var jumps = 0
    /// How far the strip is away from the top of the screen once everything rests.
    private(set) var stripTop = 0.0

    /// How many pages of the list of all calendars have been turned since it opened.
    private(set) var listPage = 0

    /// The calendars and what is read from them.
    let model: HoursModel
    /// The settings on show and what the person does with them.
    let desk: SettingsDesk
    /// How the device writes numbers, dates and times.
    let formats: Formats
    /// Measures the texts of the week above the strip.
    let widths = TextWidths()
    /// Says where the scroll view of the strip comes to rest.
    let landing: StripLanding
    /// Measures the movements, or nil when nobody has asked for it.
    let meter: StripMeter?

    /// Returns the time of the device.
    let now: @Sendable () -> Date
    /// Asks the system to show the widgets anew, or nil when they show other calendars.
    @ObservationIgnored
    var renewWidgets: (() -> Void)?

    private let turns = Turns()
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
    ///   - locale: The one of the device, which says how numbers, dates and times are
    ///     written.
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
        let unread = Facts(nil, by: settings.document, at: model.moment)
        let start = Screen(unread, room: Room(size: Size(width: 0, height: 0)))
        self.model = model
        desk = SettingsDesk(settings, on: start, unread, at: now())
        self.now = now
        self.meter = meter
        screen = start
        formats = Formats(locale: locale)
        facts = unread
        landing = StripLanding(screen: start, now: now)
        let strip = StripPicture(unread, formats)
        picture = strip
        weekPicture = WeekPicture(above: strip)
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
        let opensOther = next.place.open != screen.place.open
        // Behind the settings, the list keeps its page.
        let opensList = next.place.showsList && !screen.place.showsList
        if opensList, screen.place.open?.isOfSettings != true { listPage = 0 }
        screen = next
        // The app proposes settings only while the settings are open.
        if opensOther { showSettings() }
        let end = next.restsFrom(at: moment)
        isMoving = end > moment
        landing.follow(next)
        let heights = next.room.heights(next.pose(at: max(end, moment)))
        if stripTop != heights.strip { stripTop = heights.strip }
        let period = Period(next.place.unit, containing: next.place.day)
        if model.period != period { model.period = period }
    }

    /// Changes the screen in a way that is a movement, or a jump for who wants less motion.
    func move(_ edit: @escaping (inout Screen, Date) -> Void) {
        change { screen, moment in
            let last = screen
            edit(&screen, moment)
            guard screen.reducesMotion else { return }
            let isSame = screen.pose(at: moment) == last.pose(at: moment)
            if !isSame || screen.place != last.place { self.jumps += 1 }
        }
    }

    /// Shows the next page of the list of all calendars.
    func turnList() {
        listPage += 1
        if screen.reducesMotion { jumps += 1 }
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
        let wasInFront = self.isInFront
        self.isInFront = isInFront
        guard isInFront else {
            pinch(.lost)
            drag(.lost)
            // The system tells several times that the app is not in front.
            if wasInFront { renewWidgets?() }
            return
        }
        model.refresh()
        change { $0.comeBack(on: self.model.moment.today, at: $1) }
        // The first frame already tells of this day.
        take(News(of: model))
        exchangeSettings()
    }

    /// Keeps everything up to date until the task is cancelled.
    public func follow() async {
        await withDiscardingTaskGroup { group in
            group.addTask { await self.model.follow() }
            group.addTask { await self.followSettings() }
            group.addTask { await self.followWidgets(on: .continuous) }
            group.addTask { await self.followStore() }
            for await news in Observations({ News(of: self.model) }) {
                take(news)
            }
        }
    }

    /// Takes over the day and the figures.
    private func take(_ news: News) {
        change { screen, moment in
            guard news.today != screen.today else { return }
            if self.isInFront {
                screen.today = news.today
            } else {
                // The day of the last use is over.
                screen.comeBack(on: news.today, at: moment)
            }
        }
        facts = news.facts
        move { screen, moment in
            screen.follow(news.facts, at: moment)
            screen.openSettingsAtFirstStart(self.desk.store.document, news.facts, at: moment)
        }
        showSettings()
        picture = StripPicture(facts, formats)
        weekPicture = WeekPicture(above: picture)
        guard !picture.isEmpty else { return }
        // The first figures are there at once, and later ones go to their new heights.
        change { $0.fit(self.picture, at: self.hasFigures ? $1 : .distantPast) }
        hasFigures = true
    }

    private func followSettings() async {
        do { try await desk.store.follow() } catch { Self.report(error) }
    }

    private func exchangeSettings() {
        do { try desk.store.exchange() } catch { Self.report(error) }
    }

    deinit {
        // Nothing has to be given back.
    }
}

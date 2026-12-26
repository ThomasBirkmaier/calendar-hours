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
    /// What is known now.
    private(set) var news: News
    /// What the figures told of when the strip set out for the week that a setting changes.
    ///
    /// Further changes on the way leave it as it is, because nobody has seen the first one yet.
    private(set) var lastNews: News
    /// The days on site as they were seen before the settings said that they are not used.
    private(set) var lastOnSite: OnSiteColumn?
    /// The strip with all weeks that the newest reading knows.
    private(set) var picture: StripPicture
    /// The week above the strip, which is made from it.
    private(set) var weekPicture: WeekPicture
    /// What is read in a window beside the figures, also while it comes or goes.
    private(set) var pointing = Pointing()
    /// Whether something is on its way, so that each frame has to be drawn.
    private(set) var isMoving = false
    /// Whether the screen itself is on its way, and not only what a pointer reads on it.
    private(set) var isUnderWay = false
    /// What has hold of the strip.
    var hold = Hold()
    /// How often something beside the settings has led to them while they are open there.
    ///
    /// Their window comes to the front each time.
    var settingsCalls = 0
    /// Whether the app asks now if all settings are to be deleted.
    var asksForDeletion = false
    /// How often the picture has jumped, because the person wants less motion.
    ///
    /// The view crosses from the old picture to the new one each time.
    private(set) var jumps = 0
    /// How far the strip is away from the top of the screen once everything rests.
    private(set) var stripTop = 0.0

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

    /// When everything comes to rest after the newest change, or the distant past at rest.
    var restsFrom: Date { restsFrom(at: changed) }

    /// How long something still moves from now on, which is not positive at rest.
    private var secondsToRest: TimeInterval {
        let moment = now()
        return restsFrom(at: moment).timeIntervalSince(moment)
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
        let start = News(of: model)
        let unread = start.facts
        let blank = Screen(unread, room: Room(size: Size(width: 0, height: 0)))
        self.model = model
        desk = SettingsDesk(settings, on: blank, unread, at: now())
        self.now = now
        self.meter = meter
        screen = blank
        formats = Formats(locale: locale)
        (news, lastNews) = (start, start)
        landing = StripLanding(screen: blank, now: now)
        let strip = StripPicture(unread, formats)
        picture = strip
        weekPicture = WeekPicture(above: strip)
    }

    /// Returns when everything comes to rest, or the distant past when it rests at a moment.
    private func restsFrom(at moment: Date) -> Date {
        max(screen.restsFrom(at: moment), pointing.restsFrom(at: moment))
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
        let (last, new) = (screen.place, next.place)
        let opensOther = new.open != last.open || new.beside != last.beside
        screen = next
        pointing.read(next, at: moment)
        // The app proposes settings only while the settings are open.
        if opensOther { showSettings() }
        let end = restsFrom(at: moment)
        isMoving = end > moment
        isUnderWay = next.restsFrom(at: moment) > moment
        landing.follow(next)
        let heights = next.room.heights(next.pose(at: max(end, moment)))
        if stripTop != heights.strip { stripTop = heights.strip }
        let period = next.periodToRead(at: moment)
        if model.period != period { model.period = period }
    }

    /// Changes the screen in a way that is a movement, or a jump for who wants less motion.
    func move(_ edit: @escaping (inout Screen, Date) -> Void) {
        change { screen, moment in
            let last = screen
            edit(&screen, moment)
            guard screen.reducesMotion else { return }
            let isSame =
                screen.place == last.place && screen.listPage == last.listPage
                && screen.pose(at: moment) == last.pose(at: moment)
            if !isSame { self.jumps += 1 }
        }
    }

    /// Changes what a pointer lies over now.
    func point(_ edit: @escaping (inout Pointing) -> Void) {
        turns.take {
            var next = self.pointing
            edit(&next)
            self.read(next)
        }
    }

    /// Reads what a pointer lies over on the screen as this is now, and notes what still moves.
    private func read(_ pointing: Pointing) {
        let moment = now()
        var next = pointing
        next.read(screen, at: moment)
        if next != self.pointing { (self.pointing, changed) = (next, moment) }
        isMoving = restsFrom(at: moment) > moment
        isUnderWay = screen.restsFrom(at: moment) > moment
    }

    /// Shows the next page of the list of all calendars, unless the tap belongs to a zoom.
    func turnList() {
        guard hold.meansButton(at: now()) else { return }
        move { screen, _ in screen.turnList() }
    }

    /// Waits until everything has come to rest and lets the frames stop.
    func waitForRest() async {
        while isMoving {
            let seconds = secondsToRest
            if seconds <= 0 {
                turns.take { self.read(self.pointing) }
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
            for await next in Observations({ News(of: self.model) }) {
                take(next)
            }
        }
    }

    /// Takes over the day and the figures.
    private func take(_ next: News) {
        change { screen, moment in
            let newDay = next.moment.today
            guard newDay != screen.today else { return }
            if self.isInFront {
                screen.today = newDay
            } else {
                // The day of the last use is over.
                screen.comeBack(on: newDay, at: moment)
            }
        }
        let shown = figures(at: now()).flatMap(OnSiteColumn.init)
        news = next
        lastNews.go(on: next)
        move { screen, moment in
            let hadDaysOnSite = screen.place.countsDaysOnSite
            screen.follow(next.facts, at: moment)
            if hadDaysOnSite, !screen.place.countsDaysOnSite { self.lastOnSite = shown }
            screen.openSettingsAtFirstStart(self.desk.store.document, next.facts, at: moment)
        }
        showSettings()
        show(StripPicture(facts, formats))
    }

    /// Lets the columns go from what is on show to a new picture.
    ///
    /// One without weeks comes out of nothing, because what was on show does not count any more.
    private func show(_ next: StripPicture) {
        change { screen, moment in
            let scale = screen.scale(at: moment)
            self.picture = next.isEmpty ? next : next.replacing(self.picture, on: scale)
            self.weekPicture = WeekPicture(above: self.picture)
            if !next.isEmpty { screen.fit(self.picture, at: moment) }
        }
    }

    /// Lets the strip show the week that a setting changes, right before it changes.
    func lead(to setting: SettingsChange) {
        let settings = desk.shown.document
        change { screen, moment in
            if !screen.tellsOfLastFacts(at: moment) { self.lastNews = self.news }
            screen.show(setting, in: settings, self.news.facts, at: moment)
        }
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

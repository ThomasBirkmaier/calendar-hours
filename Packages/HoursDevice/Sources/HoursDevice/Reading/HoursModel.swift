public import CoreGraphics
public import Foundation
public import HoursCore
public import Observation

/// Keeps a reading of the calendars up to date while the app runs.
///
/// A change of the calendars, the time zone, the day or the period leads to a new look at the
/// calendars. Changes that come close together lead to one. A change of the settings evaluates the
/// last look again and asks the calendars nothing.
@MainActor
@Observable
public final class HoursModel {
    /// Everything that a look at the calendars depends on.
    private struct Demand: Equatable {
        let days: [ClosedRange<Day>]
        let changes: Int
    }

    /// What a look at the calendars has found.
    private struct Look: Equatable {
        let snapshot: Snapshot
        let use: CalendarUse
    }

    /// Everything that a reading depends on.
    private struct Basis: Equatable {
        let look: Look
        let settings: SettingsDocument
    }

    /// A reading with what its look has found besides.
    private struct Answer {
        let reading: Reading
        let use: CalendarUse
    }

    private static let minute: TimeInterval = 60

    /// The day, the time zone and the access as they are now.
    ///
    /// It changes at once, while the next reading still takes its time. So a view asks it first
    /// whether the figures of `reading` still count.
    public private(set) var moment: Moment
    /// The time that it is, without its seconds.
    ///
    /// No figure depends on it, so it has nothing to do with `moment`.
    public private(set) var time: Date
    /// The newest reading, or nil until the first one is there.
    ///
    /// It stays until the next one replaces it. After a step to a neighbour, to another length or
    /// back to today it already has the figures. After a jump further away, `summary(of:)` of the
    /// period is nil until the next reading, which means that the figures are on their way.
    public var reading: Reading? {
        answers.answer?.reading
    }
    /// How long each calendar of `reading` has been used, or nil until the first one is there.
    ///
    /// The settings offer the other calendars by it. No figure needs it.
    public var use: CalendarUse? {
        answers.answer?.use
    }

    /// The colours by which the user knows the calendars of the device.
    public private(set) var colors: [CalendarID: CGColor] = [:]

    /// Settings that nobody has confirmed yet and that the calendars are read by meanwhile, or nil.
    ///
    /// So the figures already show what a proposal would do.
    public var proposal: SettingsDocument?
    /// The settings that the calendars are read by.
    public var document: SettingsDocument { proposal ?? settings.document }

    /// The period on display, whose `daysToRead` the readings cover.
    public var period: Period

    /// How often something may have changed outside of the app, such as a calendar or the day.
    ///
    /// A step to another period and a setting of the user do not count.
    public private(set) var changes = 0

    private let looks = Newest<Look>()
    private let answers = Newest<Answer>()
    private let source: any CalendarSource
    private let settings: SettingsStore
    private let now: @Sendable () -> Date
    private let currentMoment: @Sendable () -> Moment
    private let center: NotificationCenter
    private let pause: Duration

    private var demand: Demand {
        Demand(days: period.daysToRead(today: moment.today), changes: changes)
    }

    private var basis: Basis? {
        looks.answer.map { Basis(look: $0, settings: document) }
    }

    /// Creates the model, which reads nothing before `follow` runs.
    ///
    /// - Parameters:
    ///   - source: The calendars.
    ///   - settings: The settings of the user.
    ///   - period: The period that is on display first.
    ///   - now: Returns the current time. Screenshots stand still at a time of their own.
    ///   - timeZone: Returns the time zone that the device is in.
    ///   - center: Reports a change of the day and of the time zone.
    ///   - pause: How long a change waits for others, so that they share a look.
    public init(
        source: any CalendarSource,
        settings: SettingsStore,
        period: Period,
        now: @escaping @Sendable () -> Date = { .now },
        timeZone: @escaping @Sendable () -> TimeZone = { .current },
        center: NotificationCenter = .default,
        pause: Duration = .milliseconds(100),
    ) {
        self.source = source
        self.settings = settings
        self.period = period
        self.center = center
        self.pause = pause
        self.now = now
        time = Self.fullMinute(before: now())
        currentMoment = {
            Moment(at: now(), clock: DayClock(timeZone: timeZone()), access: source.access)
        }
        moment = currentMoment()
    }

    /// Returns a time without its seconds, as a clock on the wall shows it.
    private static func fullMinute(before time: Date) -> Date {
        let minutes = (time.timeIntervalSinceReferenceDate / minute).rounded(.down)
        return Date(timeIntervalSinceReferenceDate: minutes * minute)
    }

    /// Evaluates a snapshot away from the main actor.
    @concurrent
    private static func evaluate(_ basis: Basis) async -> Answer {
        Answer(
            reading: Reading(basis.look.snapshot, settings: basis.settings),
            use: basis.look.use,
        )
    }

    /// Looks at the calendars and adds up what they hold, away from the main actor.
    ///
    /// The first look can take seconds, and the sum of many events takes longer than a frame. A
    /// source cannot promise to stay away itself: when its function is neither async nor isolated,
    /// it runs where it is called.
    @concurrent
    private static func look(
        at source: any CalendarSource,
        for demand: Demand,
        clock: DayClock,
    ) async -> Look {
        let snapshot = await source.snapshot(of: demand.days, clock: clock)
        return Look(snapshot: snapshot, use: CalendarUse(snapshot))
    }

    /// Asks for the colours away from the main actor, like for everything else.
    @concurrent
    private static func colors(of source: any CalendarSource) async -> [CalendarID: CGColor] {
        await source.colors()
    }

    /// Reads the calendars now and after each change, until the task is cancelled.
    public func follow() async {
        let signals = [
            source.changes(),
            center.signals(of: .NSCalendarDayChanged),
            center.signals(of: .NSSystemTimeZoneDidChange),
        ]
        await withDiscardingTaskGroup { group in
            for signal in signals {
                group.addTask {
                    for await _ in signal { await self.refresh() }
                }
            }
            group.addTask {
                await self.answers.follow({ self.basis }, pause: .zero, ask: Self.evaluate)
            }
            group.addTask { await self.followClock() }
            await looks.follow({ self.demand }, pause: pause, ask: look)
        }
    }

    /// Takes over the time at each full minute, until the task is cancelled.
    private func followClock() async {
        while !Task.isCancelled {
            takeTime()
            let passed = now().timeIntervalSince(time)
            // Nobody notices a second, and the device can wake up for several things at once.
            try? await Task.sleep(for: .seconds(Self.minute - passed), tolerance: .seconds(1))
        }
    }

    /// Takes over the time, which tells the views only when it is another one.
    private func takeTime() {
        let current = Self.fullMinute(before: now())
        if current != time { time = current }
    }

    /// Takes over the day, the time zone and the access at once, and asks for a new reading.
    ///
    /// The app calls it when it comes to the foreground, because the system may not have reported a
    /// change while the app was suspended.
    public func refresh() {
        moment = currentMoment()
        takeTime()
        changes += 1
    }

    /// Lets the system ask the user for the calendar access, if it is undecided.
    ///
    /// - Throws: The error of the system when it could not ask.
    public func requestAccess() async throws {
        _ = try await source.requestAccess()
        refresh()
    }

    /// Looks at the calendars and takes over what has changed meanwhile without a report.
    ///
    /// Otherwise the moment and the reading could contradict each other for good, and a view would
    /// show neither figures nor a cause.
    private func look(_ demand: Demand) async -> Look {
        let look = await Self.look(at: source, for: demand, clock: moment.clock)
        // Before the person has decided, even this question could let the system ask them.
        let isGranted = look.snapshot.access == .granted
        let found = isGranted ? await Self.colors(of: source) : [:]
        if colors != found { colors = found }
        if !Task.isCancelled, currentMoment() != moment { refresh() }
        return look
    }

    deinit {
        // Nothing has to be given back.
    }
}

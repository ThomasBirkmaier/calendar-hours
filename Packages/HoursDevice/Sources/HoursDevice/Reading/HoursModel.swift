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

    /// Everything that a reading depends on.
    private struct Basis: Equatable {
        let snapshot: Snapshot
        let settings: SettingsDocument
    }

    /// The day, the time zone and the access as they are now.
    ///
    /// It changes at once, while the next reading still takes its time. So a view asks it first
    /// whether the figures of `reading` still count.
    public private(set) var moment: Moment
    /// The newest reading, or nil until the first one is there.
    ///
    /// It stays until the next one replaces it. After a step to a neighbour, to another length or
    /// back to today it already has the figures. After a jump further away, `summary(of:)` of the
    /// period is nil until the next reading, which means that the figures are on their way.
    public var reading: Reading? {
        readings.answer
    }

    /// The colours by which the user knows the calendars of the device.
    public private(set) var colors: [CalendarID: CGColor] = [:]
    /// What the calendars of the newest look hold, or nil until the first one is there.
    ///
    /// The settings offer the other calendars by it. No figure needs it.
    public private(set) var use: CalendarUse?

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

    private let snapshots = Newest<Snapshot>()
    private let readings = Newest<Reading>()
    private let source: any CalendarSource
    private let settings: SettingsStore
    private let currentMoment: @Sendable () -> Moment
    private let center: NotificationCenter
    private let pause: Duration

    private var demand: Demand {
        Demand(days: period.daysToRead(today: moment.today), changes: changes)
    }

    private var basis: Basis? {
        snapshots.answer.map { Basis(snapshot: $0, settings: document) }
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
        currentMoment = {
            Moment(at: now(), clock: DayClock(timeZone: timeZone()), access: source.access)
        }
        moment = currentMoment()
    }

    /// Evaluates a snapshot away from the main actor.
    @concurrent
    private static func evaluate(_ basis: Basis) async -> Reading {
        Reading(basis.snapshot, settings: basis.settings)
    }

    /// Looks at the calendars away from the main actor, because the first look can take seconds.
    ///
    /// A source cannot promise that. When its function is neither async nor isolated, it runs where
    /// it is called.
    @concurrent
    private static func look(
        at source: any CalendarSource,
        for demand: Demand,
        clock: DayClock,
    ) async -> Snapshot {
        await source.snapshot(of: demand.days, clock: clock)
    }

    /// Asks for the colours away from the main actor, like for everything else.
    @concurrent
    private static func colors(of source: any CalendarSource) async -> [CalendarID: CGColor] {
        await source.colors()
    }

    /// Adds up what the calendars hold away from the main actor, because that takes longer than a
    /// frame.
    @concurrent
    private static func use(in snapshot: Snapshot) async -> CalendarUse {
        CalendarUse(snapshot)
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
                await self.readings.follow({ self.basis }, pause: .zero, ask: Self.evaluate)
            }
            await snapshots.follow({ self.demand }, pause: pause, ask: look)
        }
    }

    /// Takes over the day, the time zone and the access at once, and asks for a new reading.
    ///
    /// The app calls it when it comes to the foreground, because the system may not have reported a
    /// change while the app was suspended.
    public func refresh() {
        moment = currentMoment()
        changes += 1
    }

    /// Lets the system ask the user for the calendar access, if it is undecided.
    ///
    /// - Throws: The error of the system when it could not ask.
    public func requestAccess() async throws {
        _ = try await source.requestAccess()
        refresh()
    }

    /// Asks for a snapshot and takes over what has changed meanwhile without a report.
    ///
    /// Otherwise the moment and the reading could contradict each other for good, and a view would
    /// show neither figures nor a cause.
    private func look(_ demand: Demand) async -> Snapshot {
        let snapshot = await Self.look(at: source, for: demand, clock: moment.clock)
        async let nextColors = Self.colors(of: source)
        async let nextUse = Self.use(in: snapshot)
        let (foundColors, foundUse) = await (nextColors, nextUse)
        if colors != foundColors { colors = foundColors }
        if use != foundUse { use = foundUse }
        if !Task.isCancelled, currentMoment() != moment { refresh() }
        return snapshot
    }

    deinit {
        // Nothing has to be given back.
    }
}

public import Foundation
public import HoursCore

/// Reads the calendars and evaluates them, for the app and for the widget.
public struct HoursReader: Sendable {
    private let source: any CalendarSource

    /// Creates a reader for a source.
    public init(_ source: any CalendarSource) {
        self.source = source
    }

    /// Returns what the calendars say about a range of days.
    ///
    /// It never runs on the main actor, because the first look after a start can take seconds.
    ///
    /// - Parameters:
    ///   - days: The days to be evaluated.
    ///   - settings: What the user has set.
    ///   - timeZone: The time zone that the device is in.
    ///   - time: The current time.
    /// - Returns: The evaluation, or the cause that stands in its place.
    @concurrent
    public func read(
        _ days: ClosedRange<Day>,
        settings: SettingsDocument,
        timeZone: TimeZone,
        at time: Date,
    ) async -> Reading {
        let clock = DayClock(timeZone: timeZone)
        let calendars = await source.calendars
        let events = await source.events(on: days, clock: clock)
        // Asked last, so that an access that ends in between never leaves zero hours behind.
        let missingAccess = Reading.Cause(await source.access)

        let assignment = CalendarAssignment(settings, calendars: calendars)
        let rules = EvaluationRules(settings, calendars: assignment)
        return Reading(
            time: time,
            clock: clock,
            calendars: calendars,
            assignment: assignment,
            rules: rules,
            events: missingAccess == nil ? events : [],
            evaluation: missingAccess == nil
                ? Evaluation(of: days, events: events, rules: rules, clock: clock) : nil,
            cause: missingAccess ?? Reading.Cause(assignment),
            needsUpdate: settings.hasUnreadableChoice,
        )
    }
}

public import Foundation
public import HoursCore

/// Reads the calendars and evaluates them, for the app and for the widget.
public struct HoursReader: Sendable {
    private let source: any CalendarSource

    /// Creates a reader for a source.
    public init(_ source: any CalendarSource) {
        self.source = source
    }

    /// Returns what the calendars say about some days.
    ///
    /// It never runs on the main actor, because the first look after a start can take seconds.
    ///
    /// - Parameters:
    ///   - days: The ranges of days to be evaluated.
    ///   - settings: What the user has set.
    ///   - timeZone: The time zone that the device is in.
    ///   - time: The current time.
    /// - Returns: The evaluation, or the cause that stands in its place.
    @concurrent
    public func read(
        _ days: [ClosedRange<Day>],
        settings: SettingsDocument,
        timeZone: TimeZone,
        at time: Date,
    ) async -> Reading {
        let clock = DayClock(timeZone: timeZone)
        let snapshot = await source.snapshot(of: days, clock: clock)
        let missingAccess = Reading.Cause(snapshot.access)

        let assignment = CalendarAssignment(settings, calendars: snapshot.calendars)
        let rules = EvaluationRules(settings, calendars: assignment)
        return Reading(
            time: time,
            clock: clock,
            calendars: snapshot.calendars,
            assignment: assignment,
            rules: rules,
            events: snapshot.events,
            evaluation: missingAccess == nil
                ? Evaluation(
                    of: days.joined(),
                    events: snapshot.events,
                    rules: rules,
                    clock: clock,
                )
                : nil,
            cause: missingAccess ?? Reading.Cause(assignment),
            needsUpdate: settings.hasUnreadableChoice,
        )
    }
}

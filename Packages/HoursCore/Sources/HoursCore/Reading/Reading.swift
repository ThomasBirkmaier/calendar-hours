/// What the app and the widget know after a look at the calendars.
///
/// It depends on nothing but a snapshot and the settings. So after a change of the settings it can
/// be made again from the same snapshot, without another question to the calendars.
public struct Reading: Sendable {
    /// What the calendars held, with the time and the clock of the look.
    ///
    /// The lists of titles are made from its events, so its days always hold those around today.
    public let snapshot: Snapshot
    /// The calendars of the device that have a role.
    ///
    /// It is there to be shown. Settings that arrived since can know a calendar under another name,
    /// so a role is changed through the store of the settings, which makes its own assignment.
    public let assignment: CalendarAssignment
    /// What the user has set, for the calendars of the device.
    public let rules: EvaluationRules
    /// What the user has set about days on site, or nil for somebody who does not use them.
    ///
    /// It belongs to the settings that the figures were made by. So it and they change at once.
    public let daysOnSite: DaysOnSite?
    /// The evaluation, or nil without access.
    ///
    /// It leaves out the numbers that a missing calendar would make wrong. The hours of the other
    /// calendars stay.
    public let evaluation: Evaluation?
    /// Why the calendars leave numbers open, or nil when they do not.
    ///
    /// A number can still be absent without a cause, like the target hours without a weekly target.
    public let cause: Cause?
    /// Whether the app needs an update, because a later version on another device stored a setting
    /// that this version cannot read.
    ///
    /// The setting has no effect here, so the numbers can be wrong.
    public let needsUpdate: Bool

    /// Evaluates a snapshot by what the user has set.
    ///
    /// It can take longer than a frame, so it does not belong on the main actor.
    public init(_ snapshot: Snapshot, settings: SettingsDocument) {
        let missingAccess = Cause(snapshot.access)
        self.snapshot = snapshot
        assignment = CalendarAssignment(settings, calendars: snapshot.calendars)
        rules = EvaluationRules(settings, calendars: assignment)
        daysOnSite = settings.daysOnSite
        evaluation =
            missingAccess == nil
            ? Evaluation(
                of: snapshot.days.joined(),
                events: snapshot.events,
                rules: rules,
                clock: snapshot.clock,
            )
            : nil
        cause = missingAccess ?? Cause(assignment)
        needsUpdate = settings.hasUnreadableChoice
    }
}

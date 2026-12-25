import HoursCore

/// The calendars that can have a role, each with a tick of its own, because several can have the
/// same one.
public struct CalendarsPage: Hashable, Sendable {
    /// What a commute calendar does, or nil for the other roles and once a calendar has this one.
    ///
    /// It stands above the calendars, because the first one takes its events out of the other
    /// calendars and begins the use of days on site, which nothing else tells of until then.
    public let explanation: String?
    /// The calendars with the role that are missing on the device, then all calendars of the
    /// device without another role, those first for which more speaks, and “None” at last where the
    /// role can stay empty.
    public let choices: Slot<[CalendarChoice]>
    /// Why there is no calendar to choose, or nil when there is one.
    public let note: String?

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - role: The role that is asked for.
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers.
    init(
        for role: CalendarRole,
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        let isFirst = role == .commute && settings.daysOnSite == nil
        explanation = isFirst ? Wording.Calendars.commutes : nil
        choices = facts.snapshot.map { snapshot in
            CalendarChoices(for: role, settings, snapshot, today: facts.moment.today).all(formats)
        }
        note = choices.content?.isEmpty == true ? Self.noChoices(facts.snapshot.content) : nil
    }

    /// Returns why none of the calendars of the device can be chosen.
    private static func noChoices(_ snapshot: Snapshot?) -> String {
        snapshot?.calendars.isEmpty == true
            ? Wording.Calendars.noCalendars : Wording.Calendars.allInUse
    }
}

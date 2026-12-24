public import HoursCore

/// The calendars that can have a role, each with a tick of its own, because several can have the
/// same one.
public struct CalendarsPage: Hashable, Sendable {
    /// The calendars with the role that are missing on the device, then all calendars of the
    /// device, those first for which more speaks.
    public let choices: Slot<[CalendarChoice]>
    /// What stands instead of the calendars when the device has none, or nil.
    public let note: String?

    /// Creates the page.
    ///
    /// - Parameters:
    ///   - role: The role that is asked for.
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers.
    public init(
        for role: CalendarRole,
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        choices = facts.snapshot.map { snapshot in
            CalendarChoices(for: role, settings, snapshot, today: facts.moment.today).all(formats)
        }
        note = choices.content?.isEmpty == true ? Wording.Calendars.noCalendars : nil
    }
}

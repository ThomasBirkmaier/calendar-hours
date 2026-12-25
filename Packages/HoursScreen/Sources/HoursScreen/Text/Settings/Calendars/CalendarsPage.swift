import HoursCore

/// The calendars that can have a role, each with a tick of its own, because several can have the
/// same one.
public struct CalendarsPage: Hashable, Sendable {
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
        choices = facts.snapshot.map { snapshot in
            CalendarChoices(for: role, settings, snapshot, today: facts.moment.today).all(formats)
        }
        note =
            choices.content?.isEmpty == true
            ? Self.noChoices(facts.snapshot.content?.calendars ?? []) : nil
    }

    /// Returns why none of the calendars of the device can be chosen.
    private static func noChoices(_ calendars: [DeviceCalendar]) -> String {
        calendars.isEmpty ? Wording.Calendars.noCalendars : Wording.Calendars.allInUse
    }
}

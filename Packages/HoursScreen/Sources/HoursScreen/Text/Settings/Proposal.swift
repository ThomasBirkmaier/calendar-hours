import Foundation
import HoursCore

/// What the app has found in the calendars at the first start, and what the person has answered.
///
/// Nothing of it counts before the person confirms it.
struct Proposal {
    /// Whether the name of a calendar speaks for a role.
    let hasFoundRoles: Bool
    /// Sets everything that is proposed.
    let change: SettingsChange
    /// What would be set after the confirmation.
    let settings: SettingsDocument

    /// Creates the proposal, or nil before the calendars are known and once a calendar has got a
    /// role, maybe on another device and even if none has one any more.
    ///
    /// - Parameters:
    ///   - answers: What the person has changed in the proposal, in this order.
    ///   - settings: What is set.
    ///   - facts: What is known.
    init?(_ answers: [SettingsChange], _ settings: SettingsDocument, _ facts: Facts) {
        guard settings.decidedCalendars.isEmpty, let calendars = facts.snapshot.content?.calendars
        else { return nil }
        let roles = Self.roles(settings, calendars)
        let changes = roles + answers
        hasFoundRoles = !roles.isEmpty
        change = .all(changes)
        // The changes have no time of their own. Each one still counts, because a choice is always
        // later than the one it replaces.
        self.settings = changes.reduce(into: settings) { settings, change in
            try? change.apply(to: &settings, at: .distantPast)
        }
    }

    /// Returns the roles that the names of the calendars speak for.
    private static func roles(
        _ settings: SettingsDocument,
        _ calendars: [DeviceCalendar],
    ) -> [SettingsChange] {
        let suggested = settings.suggestedRoles(for: calendars)
        return calendars.compactMap { calendar in
            suggested[calendar.id]
                .map { role in
                    .role(RoleChange(role: role, calendar: calendar, calendars: calendars))
                }
        }
    }
}

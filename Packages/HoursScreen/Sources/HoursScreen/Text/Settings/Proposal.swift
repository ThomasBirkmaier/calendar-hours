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
        guard settings.decidedCalendars.isEmpty else { return nil }
        let roles = Self.roles(settings, facts.snapshot.content?.calendars ?? [])
        // Which titles are commutes depends on the work calendar, and so on the answers.
        let answered = Self.settings(settings, after: roles + answers)
        guard let titles = facts.titles(for: .commute, by: answered).content else { return nil }
        let changes = roles + Self.commutes(settings, titles) + answers
        hasFoundRoles = !roles.isEmpty
        change = .all(changes)
        self.settings = Self.settings(settings, after: changes)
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

    /// Returns those of the titles that speak for a commute.
    private static func commutes(
        _ settings: SettingsDocument,
        _ titles: [TitleEvidence],
    ) -> [SettingsChange] {
        settings.suggestedCommutes(among: titles.map(\.option))
            .map { .title(TitleChange(title: $0.title, list: .commute, isSelected: true)) }
    }

    /// Returns settings after some changes, only to look at them.
    ///
    /// The changes have no time of their own. Each one still counts, because a choice is always
    /// later than the one it replaces.
    private static func settings(
        _ settings: SettingsDocument,
        after changes: [SettingsChange],
    ) -> SettingsDocument {
        changes.reduce(into: settings) { settings, change in
            try? change.apply(to: &settings, at: .distantPast)
        }
    }
}

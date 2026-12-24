import Foundation
public import HoursCore

/// The settings at the first start, with everything that the app has found in the calendars.
///
/// Nothing on it counts before the person confirms it. As long as the page exists, it stands where
/// the settings stand otherwise.
public struct FirstRunPage: Hashable, Sendable {
    /// What stands above the sentences.
    public let introduction: String
    /// The sentences from the top to the bottom.
    public let sentences: [SettingsSentence]
    /// What would be set after the confirmation.
    ///
    /// The questions behind the words and the figures below them are made from it, so the person
    /// sees at once what an answer does.
    public let proposal: SettingsDocument
    /// Confirms everything.
    public let start: ChangeButton

    /// Creates the page, or nil when a calendar has a role already, maybe from another device, and
    /// before the calendars are known.
    ///
    /// - Parameters:
    ///   - answers: What the person has changed on this page, in this order. The app keeps it only
    ///     until the confirmation.
    ///   - settings: What is set.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers and dates.
    public init?(
        _ answers: [SettingsChange],
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard settings.assignedCalendars.isEmpty else { return nil }
        let roles = Self.roles(settings, facts.snapshot.content?.calendars ?? [])
        // Which titles are commutes depends on the work calendar, and so on the answers.
        let answered = Self.settings(settings, after: roles + answers)
        guard let titles = facts.titles(for: .commute, by: answered).content else { return nil }
        let changes = roles + Self.commutes(settings, titles) + answers
        introduction = roles.isEmpty ? Wording.Settings.nothingFound : Wording.Settings.found
        proposal = Self.settings(settings, after: changes)
        sentences = SettingsPage(proposal, facts, formats).sentences
        start = ChangeButton(title: Wording.Settings.start, change: .all(changes))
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

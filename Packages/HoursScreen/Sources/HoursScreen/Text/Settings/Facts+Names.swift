import Foundation
import HoursCore

/// The names that a sentence of the settings joins.
///
/// They stand in the order of the calendar app, which is the one that the person knows.
extension Facts {
    /// Returns the names of the calendars with a role in some settings, each one once.
    ///
    /// They stand in the order in which the device lists them, those that are missing at last. As
    /// long as nobody knows the calendars, they stand in the order of the alphabet.
    func calendarNames(for role: CalendarRole, by settings: SettingsDocument) -> [String] {
        let assigned = settings.assignedCalendars.filter { $0.value == role }.keys.names
        guard let roles = assignment(by: settings).content?.roles,
            let calendars = snapshot.content?.calendars
        else { return assigned }
        let found = calendars.filter { roles[$0.id] == role }.map(\.description.name)
        return (found + missingCalendars(for: role, by: settings))
            .reduce(into: []) { names, name in if !names.contains(name) { names.append(name) } }
    }

    /// Returns the names of the titles that are selected for a list in some settings.
    ///
    /// They stand in the order in which the calendar has their first events in this year, those
    /// without an event at last. As long as nobody knows the events, they stand in the order of the
    /// alphabet.
    func titleNames(in list: TitleList, by settings: SettingsDocument) -> [String] {
        guard let titles = titles(for: list, by: settings).content else {
            return settings.titles(in: list).map(\.name).sorted()
        }
        return titles.filter(\.option.isSelected)
            .map { (start: $0.firstStart ?? .distantFuture, name: $0.option.title.name) }
            .sorted { $0 < $1 }
            .map(\.name)
    }
}

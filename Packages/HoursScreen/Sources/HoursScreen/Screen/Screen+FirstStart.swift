public import Foundation
public import HoursCore

extension Screen {
    /// Opens the settings when no calendar has ever had a role, so that the person sees what the
    /// app has found in the calendars.
    ///
    /// The app calls it with everything new that it knows. It decides once, as soon as the
    /// calendars are known: whoever closes the settings is not asked again before the next start.
    public mutating func openSettingsAtFirstStart(
        _ settings: SettingsDocument,
        _ facts: Facts,
        at moment: Date,
    ) {
        guard !knowsWhetherFirstStart, facts.snapshot.content != nil else { return }
        knowsWhetherFirstStart = true
        guard settings.decidedCalendars.isEmpty, place.open == nil, !place.hasSettings else {
            return
        }
        take(.tap(.settings(nil)), at: moment)
    }

    /// Closes the settings with their question, above the figures or beside them, if they are open.
    ///
    /// The app calls it once all settings are deleted. Otherwise the first start would come up in
    /// their place, with “Start” where “Done” was.
    public mutating func closeSettings(at moment: Date) {
        if place.hasSettings { take(.tap(.settings(nil)), at: moment) }
    }
}

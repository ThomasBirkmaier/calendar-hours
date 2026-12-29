import HoursCore

/// What the settings show of the calendars.
///
/// A changed setting is on show at once, while the reading that follows it still takes its time. So
/// these are made from the settings themselves and not taken from the reading.
extension Facts {
    /// Returns the calendars of the device that have a role in some settings.
    func assignment(by settings: SettingsDocument) -> Slot<CalendarAssignment> {
        snapshot.map { CalendarAssignment(settings, calendars: $0.calendars) }
    }

    /// Returns the rules that follow from some settings.
    func rules(by settings: SettingsDocument) -> Slot<EvaluationRules> {
        assignment(by: settings).map { EvaluationRules(settings, calendars: $0) }
    }

    /// Returns the calendars that have a role in some settings but are missing on the device, or
    /// none as long as nobody knows.
    func missingCalendars(
        for role: CalendarRole,
        by settings: SettingsDocument,
    ) -> [CalendarDescription] {
        let missing = assignment(by: settings).map(\.missing).content ?? [:]
        return missing.filter { $0.value == role }.map(\.key)
    }

    /// Returns whether there are holidays and nobody has said yet which of them are off.
    ///
    /// Nothing is asked before the first reading, nor while a holiday calendar is missing: what is
    /// selected can belong to that one, and its cause comes first.
    func asksForHolidays(by settings: SettingsDocument) -> Bool {
        guard let events = snapshot.content?.allDayEvents, let rules = rules(by: settings).content,
            missingCalendars(for: .holidays, by: settings).isEmpty
        else { return false }
        return rules.needsHolidays(among: events)
    }

    /// Returns the titles that can be selected for a list, in the order in which they are offered.
    func titles(
        for list: TitleList,
        by settings: SettingsDocument,
    ) -> Slot<[TitleEvidence]> {
        rules(by: settings)
            .flatMap { rules in
                snapshot.map { snapshot in
                    TitleEvidence.all(
                        for: list,
                        in: snapshot.allDayEvents,
                        rules: rules,
                        today: moment.today,
                    )
                }
            }
    }
}

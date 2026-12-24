import HoursCore

/// What the settings show of the calendars.
///
/// A changed setting is on show at once, while the reading that follows it still takes its time. So
/// these are made from the settings themselves and not taken from the reading.
extension Facts {
    /// The calendars of the device and their events.
    var snapshot: Slot<Snapshot> { reading.map(\.snapshot) }

    /// Returns the calendars of the device that have a role in some settings.
    private func assignment(by settings: SettingsDocument) -> Slot<CalendarAssignment> {
        snapshot.map { CalendarAssignment(settings, calendars: $0.calendars) }
    }

    /// Returns the rules that follow from some settings.
    func rules(by settings: SettingsDocument) -> Slot<EvaluationRules> {
        assignment(by: settings).map { EvaluationRules(settings, calendars: $0) }
    }

    /// Returns the titles of the calendars that have a role in some settings but are missing on
    /// the device, or none as long as nobody knows.
    func missingCalendars(for role: CalendarRole, by settings: SettingsDocument) -> [String] {
        let missing = assignment(by: settings).map(\.missing).content ?? [:]
        return missing.filter { $0.value == role }.map(\.key.title).sorted()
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
                        in: snapshot.events,
                        rules: rules,
                        clock: snapshot.clock,
                        today: moment.today,
                    )
                }
            }
    }
}

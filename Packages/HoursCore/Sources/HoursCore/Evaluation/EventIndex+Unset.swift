extension EventIndex {
    /// Sorts events as if the user had set nothing, so that every calendar is an other one.
    init(
        _ events: some Sequence<CalendarEvent>,
        on days: ClosedRange<Day>,
        clock: DayClock,
    ) {
        let nothing = SettingsDocument()
        let calendars = CalendarAssignment(nothing, calendars: [])
        self.init(
            events,
            on: [days],
            rules: EvaluationRules(nothing, calendars: calendars),
            clock: clock,
        )
    }
}

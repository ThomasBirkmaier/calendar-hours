import HoursCore

/// What is open while the other calendars are on show.
struct OpenCalendars: Hashable {
    /// The state in which nothing is.
    static let nothing = Self(open: nil, marked: nil, turns: nil)

    /// What is open, or nil at rest.
    let open: Place.Open?
    /// Whose titles the open list marks, because it has taken their place, or nil.
    let marked: TitleSource?
    /// How many pages of the calendars have been turned where each of them opens by itself, as in
    /// a wide window, or nil where all of them open in a list.
    let turns: Int?

    /// Whether the list or the titles of a calendar or of the work are open.
    var isAny: Bool {
        switch open {
        case .others, .work, .other: true
        case .hours, .attendance, .remaining, .settings, nil: false
        }
    }

    /// Returns the calendars that are named with their hours in a period around a day, the one with
    /// the most hours in the year first.
    ///
    /// The one on the strip stays, also in a year without any of its events.
    func shown(
        of calendars: [DeviceCalendar],
        by evaluation: Evaluation,
        at day: Day,
    ) -> [DeviceCalendar] {
        let named = evaluation.otherCalendars(
            among: calendars,
            in: Period(.week, containing: day),
            Period(.year, containing: day),
        )
        let onStrip = calendars.filter { calendar in
            calendar.id == open?.calendar || marked == .calendar(calendar.id)
        }
        return named + onStrip.filter { !named.contains($0) }
    }
}

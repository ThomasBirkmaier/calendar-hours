import HoursCore

/// The sums of a period as an English device writes them, or nil where there are none.
struct ShownFigures {
    let actual: String?
    let withCommute: String?
    let target: String?
    /// The actual hours minus the target hours.
    let difference: String?
    let attendance: String?
    /// The hours of each other calendar that has a timed event in the period.
    let otherCalendars: [CalendarID: String]

    init(_ summary: HoursSummary) {
        let format = HoursFormat.english
        actual = summary.actual.map(format.hours)
        withCommute = summary.withCommute.map(format.hours)
        target = summary.target.map(format.hours)
        difference = summary.actual.flatMap { actual in
            summary.target.map { format.difference(actual, $0) }
        }
        attendance = summary.attendance.map(format.percent)
        otherCalendars = summary.otherCalendars.mapValues(format.hours)
    }
}

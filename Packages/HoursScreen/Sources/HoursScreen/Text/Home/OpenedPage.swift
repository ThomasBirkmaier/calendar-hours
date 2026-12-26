import HoursCore

/// What stands on the home screen only because the person has opened it.
///
/// The days of an opened week belong to the page of the week, and what a month or a year is made of
/// to the strip.
public enum OpenedPage: Hashable, Sendable {
    /// The weekdays behind an attendance rate or behind the on-site goal.
    case attendance(AttendancePage)
    /// The titles of an other calendar or of the work.
    case calendar(OtherCalendarPage)
    /// The settings, above the figures.
    case settings(SettingsPage)

    /// Creates what is open, or nil when nothing is or all of it stands elsewhere.
    ///
    /// - Parameters:
    ///   - open: What is open.
    ///   - title: The title whose events are open among others, or nil.
    ///   - day: The day that says which week, month and year the figures tell of.
    ///   - settings: What is set, or what the app proposes.
    ///   - facts: What is known.
    ///   - formats: How the device writes numbers, dates and times.
    init?(
        _ open: Place.Open?,
        showing title: EventTitle?,
        at day: Day,
        _ settings: ShownSettings,
        _ facts: Facts,
        _ formats: Formats,
    ) {
        guard let open else { return nil }
        let period = Period(open.unit, containing: day)
        switch open {
        case .attendance, .remaining:
            // The goal belongs to a month and counts the same days as its rate.
            self = .attendance(AttendancePage(of: period, facts, formats))
        case .work, .other:
            let page = OtherCalendarPage(
                open.calendar,
                showing: title,
                in: open.unit,
                at: day,
                facts,
                formats,
            )
            self = .calendar(page)
        case .settings(let question):
            self = .settings(SettingsPage(settings, question, facts, formats))
        case .hours, .others: return nil
        }
    }
}

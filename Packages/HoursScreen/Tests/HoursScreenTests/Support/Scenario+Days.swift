import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns the screen once something has been opened.
    func screen(_ open: Place.Open?) -> Screen {
        var screen = Screen.on(today, settings)
        if let open { screen.take(.tap(open), at: start) }
        return screen
    }

    /// Returns the state of the screen once something has been opened and everything rests.
    func state(_ open: Place.Open?) -> OpenState {
        let screen = screen(open)
        return OpenState(of: screen, at: screen.restsFrom(at: start), facts)
    }

    /// Returns what the person has opened for the period of a day, by default of today.
    func opened(_ open: Place.Open, at day: Day? = nil) -> OpenedPage? {
        OpenedPage(open, at: day ?? today, shown, facts, .british)
    }

    /// Returns the days of the week of a day, by default of this week.
    func days(of day: Day? = nil) -> [DayRow] {
        week(of: day).days.content ?? []
    }

    /// Returns what the strip shows of the month or year of a day beside what is open, by default
    /// of today, or nil when it shows no parts.
    func strip(beside open: Place.Open?, at day: Day? = nil) -> Slot<[PeriodPart]>? {
        PeriodPart.all(beside: open, at: day ?? today, facts, .british)
    }

    /// Returns the weeks or months on this strip.
    func parts(of open: Place.Open, at day: Day? = nil) -> [PeriodPart] {
        strip(beside: open, at: day)?.content ?? []
    }

    /// Returns what is behind an open attendance rate or behind the remaining on-site days, by
    /// default at today.
    func attendancePage(of open: Place.Open, at day: Day? = nil) -> AttendancePage? {
        if case .attendance(let page) = opened(open, at: day) { page } else { nil }
    }

    /// Returns the days on this page.
    func attendance(of open: Place.Open, at day: Day? = nil) -> [AttendanceDay] {
        attendancePage(of: open, at: day)?.days.content ?? []
    }

    /// Returns what is behind the hours of an other calendar in the period of a length around a
    /// day, by default around today.
    func other(_ calendar: String, in unit: Period.Unit, at day: Day? = nil) -> OtherCalendarPage? {
        let open = Place.Open.other(CalendarID(calendar), unit)
        return if case .calendar(let page) = opened(open, at: day) { page } else { nil }
    }

    /// Returns the page of a day.
    func page(of day: Day, _ formats: Formats = .british) -> DayPage {
        DayPage(of: day, facts, formats)
    }
}

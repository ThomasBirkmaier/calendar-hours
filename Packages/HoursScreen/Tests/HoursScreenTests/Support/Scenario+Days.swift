import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what is behind an open figure of the week, month or year of a day, by default of
    /// today.
    func breakdown(
        of open: Place.Open,
        at day: Day? = nil,
        region: String = "en_GB",
    ) -> Breakdown? {
        Breakdown(
            of: open,
            at: day ?? today,
            facts,
            Formats(locale: Locale(identifier: region)),
        )
    }

    /// Returns the days of the opened week of a day, by default of this week.
    func days(of day: Day? = nil) -> [DayRow] {
        if case .days(let days) = breakdown(of: .hours(.week), at: day) {
            days.content ?? []
        } else {
            []
        }
    }

    /// Returns the weeks or months behind an open figure of the month or year of a day, by default
    /// of today.
    func parts(of open: Place.Open, at day: Day? = nil) -> [PeriodPart] {
        if case .parts(let parts) = breakdown(of: open, at: day) {
            parts.content ?? []
        } else {
            []
        }
    }

    /// Returns the days behind an open attendance rate or behind the remaining on-site days, by
    /// default at today.
    func attendance(of open: Place.Open, at day: Day? = nil) -> [AttendanceDay] {
        if case .attendance(let days, _) = breakdown(of: open, at: day) {
            days.content ?? []
        } else {
            []
        }
    }

    /// Returns the rates of the months behind the open attendance rate of a period of a length
    /// around today.
    func rates(of unit: Period.Unit) -> Slot<[PeriodPart]> {
        if case .attendance(_, let months) = breakdown(of: .attendance(unit)) {
            months
        } else {
            .waiting
        }
    }

    /// Returns what is behind the hours of an other calendar in the period of a length around a
    /// day, by default around today.
    func other(_ calendar: String, in unit: Period.Unit, at day: Day? = nil) -> OtherCalendarPage? {
        let open = Place.Open.other(CalendarID(calendar), unit)
        return if case .calendar(let page) = breakdown(of: open, at: day) { page } else { nil }
    }

    /// Returns the page of a day.
    func page(of day: Day, region: String = "en_GB") -> DayPage {
        DayPage(of: day, facts, Formats(locale: Locale(identifier: region)))
    }
}

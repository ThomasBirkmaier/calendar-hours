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

    /// Returns the page of a day.
    func page(of day: Day, region: String = "en_GB") -> DayPage {
        DayPage(of: day, facts, Formats(locale: Locale(identifier: region)))
    }
}

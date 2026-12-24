import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what the home screen says about the week of a day, by default about this week.
    func week(of day: Day? = nil, _ formats: Formats = .british) -> WeekPage {
        WeekPage(of: day ?? today, facts, formats)
    }
}

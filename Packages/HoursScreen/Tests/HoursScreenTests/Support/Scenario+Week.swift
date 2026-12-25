import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what the home screen says about the week of a day, by default about this week and
    /// with nothing open.
    func week(
        of day: Day? = nil,
        _ formats: Formats = .british,
        beside open: Place.Open? = nil,
    ) -> WeekPage {
        WeekPage(of: day ?? today, state(open), facts, formats)
    }
}

extension WeekPage {
    /// The reasons for all days off below the line of the week.
    var daysOff: [DaysOff] {
        if case .daysOff(let lines) = note { lines.first?.daysOff ?? [] } else { [] }
    }

    /// Creates the page of the week of a day, whose line stands above the strip as well.
    init(of day: Day, _ state: OpenState, _ facts: Facts, _ formats: Formats) {
        let week = Period(.week, containing: day)
        self.init(of: day, noteOf: week, state, facts, formats)
    }
}

import Foundation
import HoursCore

@testable import HoursScreen

extension Screen {
    /// Returns the names of periods as the screen shows them at a moment, a week with its dates.
    func names(
        _ units: [Period.Unit],
        at moment: Date,
        _ formats: Formats = .british,
    ) -> [String] {
        units.flatMap { unit in
            let name = PeriodName(period(unit, at: moment), today: today, format: formats.dates)
            return [name.title, name.dates].compactMap(\.self)
        }
    }
}

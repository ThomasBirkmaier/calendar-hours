import Foundation
import HoursCore

@testable import HoursScreen

extension Screen {
    /// Returns the names of periods as the screen shows them at a moment, a week with its dates.
    func names(_ units: [Period.Unit], at moment: Date, region: String = "en_GB") -> [String] {
        let format = DateFormat(locale: Locale(identifier: region))
        return units.flatMap { unit in
            let name = PeriodName(period(unit, at: moment), today: today, format: format)
            return [name.title, name.dates].compactMap(\.self)
        }
    }
}

import Foundation
import HoursCore

@testable import HoursScreen

/// The moment at which the tests start.
let start = Date(timeIntervalSinceReferenceDate: 800_000_000)

extension Screen {
    /// Creates a screen on a day, by default Wednesday, 14 October 2026.
    static func on(_ today: Day = Day(14, in: Month(10, of: 2_026))) -> Self {
        Self(today: today)
    }

    /// Whether the figures tell of the week under the cursor.
    func tellsOfWeekUnderCursor(at moment: Date) -> Bool {
        Weeks.number(of: day(at: moment)) == Int(pose(at: moment).week.rounded())
    }

    /// Whether everything comes to rest where the place wants it, soon after a moment.
    func rests(soonAfter moment: Date) -> Bool {
        restsFrom < moment + 3 && pose(at: max(restsFrom, moment)) == Pose(at: place)
            && day(at: max(restsFrom, moment)) == place.day
    }
}

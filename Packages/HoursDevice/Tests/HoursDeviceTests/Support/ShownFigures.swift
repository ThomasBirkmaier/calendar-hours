import Foundation
import HoursCore

/// The sums of a week as an English device writes them, or nil where there are none.
struct ShownFigures {
    let actual: String?
    let target: String?
    let attendance: String?

    init(_ summary: HoursSummary) {
        let format = HoursFormat(locale: Locale(identifier: "en"))
        actual = summary.actual.map(format.hours)
        target = summary.target.map(format.hours)
        attendance = summary.attendance.map(format.percent)
    }
}

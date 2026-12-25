import Foundation
import HoursScreen

extension Session {
    /// Returns where VoiceOver stops above the strip and on it at a moment.
    ///
    /// - Parameters:
    ///   - moment: The moment whose figures are spoken.
    ///   - measures: Where everything stands at this moment.
    /// - Returns: The stops, or none without calendar access.
    func stops(at moment: Date, _ measures: HomeMeasures) -> [HomeMeasures.VoiceStop] {
        guard let figures = figures(at: moment) else { return [] }
        return measures.stops(of: figures, days(in: week(at: moment, figures.week.note)))
    }
}

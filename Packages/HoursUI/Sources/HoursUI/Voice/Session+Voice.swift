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
        let week = week(at: moment, figures.week.note)
        let openDay = openDay(of: figures, in: week, measures)
        let line = figures.others.flatMap { measures.lineup(of: $0, widths) }?.line
        return measures.stops(of: figures, days(in: week), week.note?.word, openDay, line)
    }
}

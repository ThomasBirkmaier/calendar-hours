import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip that is only looked at.
struct HomePicture: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The days of the week and the places of their texts.
    let week: WeekDrawing
    /// The lines around what is open.
    let frames: [Mark]
    /// Whether nothing is open.
    let isAtRest: Bool
    /// The days on site that are open, or the last ones that were.
    let openRate: Step?
    /// Where everything stands.
    let measures: HomeMeasures

    private var hasRate: Bool { figures.hasDaysOnSite }

    var body: some View {
        Board {
            Hairlines(hasRate: hasRate, measures: measures)
            WeekMarks(marks: week.marks, frames: frames).fills(measures.whole)
            WeekName(
                name: figures.week.name,
                isBesideRate: openRate == .tap(.attendance(.week)),
                measures: measures,
            )
            WeekHours(week: figures.week, isAtRest: isAtRest, measures: measures)
            WeekDifference(text: figures.week.difference.content?.text, measures: measures)
            WeekNoteText(note: figures.week.note, place: week.note)
            days
            if let title = figures.week.rateTitle, let onSite = figures.week.onSite {
                WeekRate(title: title, onSite: onSite, measures: measures)
            }
            WeekRateBar(part: hasRate ? figures.week.onSite?.rate.part : nil, measures: measures)
            row(figures.month, top: measures.heights.month)
            row(figures.year, top: measures.heights.month + measures.heights.row)
        }
    }

    /// The texts of the days of the opened week.
    @ViewBuilder
    private var days: some View {
        let known = figures.week.days.content ?? []
        ForEach(week.rows) { place in
            if let day = known.first(where: { $0.id == place.id }) {
                DayTexts(day: day, place: place)
            }
        }
    }

    /// Returns the row of the month or the year.
    private func row(_ row: PeriodRow, top: Double) -> some View {
        PeriodRowView(
            row: row,
            onSite: figures.onSite(beside: row),
            openRate: openRate,
            top: top,
            measures: measures,
        )
    }
}

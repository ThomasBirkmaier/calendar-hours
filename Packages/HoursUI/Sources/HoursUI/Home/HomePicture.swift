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
    /// The length of the period whose days on site are open, or of the last ones that were.
    let daysOnSite: Period.Unit?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the drawing, or nil.
    let meter: StripMeter?

    private var hasRate: Bool { figures.hasDaysOnSite }
    private var isBesideRate: Bool { daysOnSite == .week }

    var body: some View {
        Board {
            Hairlines(hasRate: hasRate, measures: measures)
            WeekName(
                name: figures.week.name,
                isBesideRate: isBesideRate,
                measures: measures,
            )
            WeekHours(week: figures.week, isAtRest: isAtRest, measures: measures)
            WeekDifference(text: figures.week.difference.content?.text, measures: measures)
            WeekNoteText(note: figures.week.note, place: week.note)
            days
            if let title = figures.week.rateTitle, let onSite = figures.week.onSite {
                WeekRate(
                    title: title,
                    onSite: onSite,
                    isOpen: isBesideRate,
                    measures: measures,
                )
            }
            WeekRateBar(part: hasRate ? figures.week.onSite?.rate.part : nil, measures: measures)
            row(figures.month, .month, top: measures.heights.month)
            row(figures.year, .year, top: measures.heights.month + measures.heights.row)
            WeekMarks(marks: week.marks, frames: frames, meter: meter).fills(measures.whole)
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
    private func row(_ row: PeriodRow, _ unit: Period.Unit, top: Double) -> some View {
        PeriodRowView(
            row: row,
            onSite: figures.onSite(beside: row),
            hasSign: daysOnSite == unit,
            top: top,
            measures: measures,
        )
    }
}

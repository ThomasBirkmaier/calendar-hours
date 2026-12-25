import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip that is only looked at.
struct HomePicture: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// What stands below the line of the week, or stood there before it opened.
    let note: WeekPage.Note?
    /// The figure that is open, or the last one.
    let trail: FrameTrail
    /// Where everything stands.
    let measures: HomeMeasures

    private var hasRate: Bool { figures.hasDaysOnSite }

    var body: some View {
        Board {
            Hairlines(hasRate: hasRate, measures: measures)
            WeekName(
                name: figures.week.name,
                isBesideFrame: trail.figure == .tap(.attendance(.week)),
                travels: trail.travels,
                measures: measures,
            )
            WeekHours(
                week: figures.week,
                isAtRest: figures.opened == nil && !trail.isOpen,
                measures: measures,
            )
            WeekNoteText(note: note, measures: measures)
            if let title = figures.week.rateTitle, let onSite = figures.week.onSite {
                WeekRate(title: title, onSite: onSite, measures: measures)
            }
            WeekRateBar(part: hasRate ? figures.week.onSite?.rate.part : nil, measures: measures)
            rows
            OpenFrame(trail: trail, measures: measures)
        }
    }

    /// The rows of the month and the year.
    @ViewBuilder
    private var rows: some View {
        PeriodRowView(
            row: figures.month,
            onSite: figures.onSite(beside: figures.month),
            trail: trail,
            top: measures.heights.month,
            measures: measures,
        )
        PeriodRowView(
            row: figures.year,
            onSite: figures.onSite(beside: figures.year),
            trail: trail,
            top: measures.heights.month + measures.heights.row,
            measures: measures,
        )
    }
}

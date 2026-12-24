import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip that is only looked at.
struct HomePicture: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The figure that is open, or the last one.
    let trail: FrameTrail
    /// Where everything stands.
    let measures: HomeMeasures

    private var hasRate: Bool { figures.hasDaysOnSite }
    /// Whether the days on site of the week are open or still close.
    private var showsRateOfWeek: Bool { trail.figure == .tap(.attendance(.week)) }

    var body: some View {
        Board {
            Hairlines(hasRate: hasRate, measures: measures)
            WeekName(name: figures.week.name, isBesideFrame: showsRateOfWeek, measures: measures)
            WeekHours(
                week: figures.week,
                isAtRest: figures.opened == nil && !trail.isOpen,
                measures: measures,
            )
            WeekNoteText(note: figures.week.note, measures: measures)
            if let title = figures.week.rateTitle, let onSite = figures.week.onSite {
                WeekRate(title: title, onSite: onSite, measures: measures)
            }
            WeekRateBar(part: hasRate ? figures.week.onSite?.rate.part : nil, measures: measures)
            PeriodRowView(
                row: figures.month,
                onSite: figures.onSite(beside: figures.month),
                top: measures.heights.month,
                measures: measures,
            )
            PeriodRowView(
                row: figures.year,
                onSite: figures.onSite(beside: figures.year),
                top: measures.heights.month + measures.heights.row,
                measures: measures,
            )
            OpenFrame(trail: trail, measures: measures)
        }
    }
}

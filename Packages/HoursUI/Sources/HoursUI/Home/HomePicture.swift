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
    private var showsRateOfWeek: Bool { trail.figure == figures.week.rate.step }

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
            if hasRate {
                WeekRate(week: figures.week, measures: measures)
            }
            WeekRateBar(part: hasRate ? figures.week.rate.part : nil, measures: measures)
            PeriodRowView(
                row: figures.month,
                hasRate: hasRate,
                top: measures.heights.month,
                measures: measures,
            )
            PeriodRowView(
                row: figures.year,
                hasRate: hasRate,
                top: measures.heights.month + measures.heights.row,
                measures: measures,
            )
            OpenFrame(trail: trail, measures: measures)
        }
    }
}

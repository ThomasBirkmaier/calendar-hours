import HoursScreen
import SwiftUI

/// A month or a year: its name, its hours with their bar, and its days on site.
struct PeriodRowView: View {
    /// What the row says.
    let row: PeriodRow
    /// Whether there is a column of days on site.
    let hasRate: Bool
    /// The upper edge of the row.
    let top: Double
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        PeriodTitle(row: row, top: top, measures: measures)
        PeriodHours(row: row, top: top, measures: measures)
        if hasRate {
            PeriodRate(row: row, top: top, measures: measures)
        }
        Fading(value: hasRate ? row.rate.part : nil) { part in
            RateBar(
                part: part,
                goal: row.goal,
                thickness: RateBar.thickness,
                grid: measures.grid,
            )
        }
        .fills(
            measures.bar(
                at: top + measures.heights.rowLine,
                from: measures.columns.share,
                to: measures.columns.right,
            )
        )
    }
}

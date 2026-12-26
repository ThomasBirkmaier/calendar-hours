import HoursScreen
import SwiftUI

/// A month or a year: its name, its hours with their bar, and its days on site.
struct PeriodRowView: View {
    /// What the row says.
    let row: PeriodRow
    /// Its days on site, or nil when there is no column for them.
    let onSite: OnSiteFigures?
    /// Whether these days on site are open, or still go.
    let hasSign: Bool
    /// The upper edge of the row.
    let top: Double
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        PeriodTitle(row: row, top: top, measures: measures)
        PeriodHours(row: row, top: top, measures: measures)
        if let onSite {
            PeriodRate(
                onSite: onSite,
                hasSign: hasSign,
                top: top,
                measures: measures,
            )
        }
        Fading(value: onSite, isInstant: measures.movesDaysOnSite) { onSite in
            RateBar(
                part: onSite.rate.part,
                goal: onSite.goal,
                thickness: RateBar.thickness,
                grid: measures.grid,
            )
        }
        .opacity(measures.strengthOfBars)
        .fills(
            measures.bar(
                at: top + measures.heights.month.bar,
                from: measures.columns.share,
                to: measures.columns.shareEnd,
            )
        )
    }
}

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
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        PeriodTitle(row: row, place: place, measures: measures)
        PeriodHours(row: row, place: place, measures: measures)
        if let onSite {
            PeriodRate(
                onSite: onSite,
                hasSign: hasSign,
                place: place,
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
                at: place.height(of: \.bar),
                from: place.columns.share,
                to: place.columns.shareEnd,
            )
        )
    }
}

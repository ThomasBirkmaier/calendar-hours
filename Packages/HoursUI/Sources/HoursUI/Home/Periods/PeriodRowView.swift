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
    /// Measures the texts.
    let widths: TextWidths

    var body: some View {
        let words = PeriodWords(of: row, onSite, in: place, widths)
        Group {
            PeriodTitle(row: row, name: words.name, place: place, measures: measures)
            PeriodHours(row: row, part: words.part, place: place, measures: measures)
            Group {
                if let onSite {
                    PeriodRate(
                        onSite: onSite,
                        unit: row.hours.unit,
                        remaining: words.remaining,
                        hasSign: hasSign,
                        place: place,
                        measures: measures,
                    )
                }
                bar
            }
            .opacity(place.columns.seen)
        }
        .opacity(place.heights.seen)
    }

    private var bar: some View {
        Fading(value: onSite, isInstant: measures.movesDaysOnSite) { onSite in
            RateBar(
                part: onSite.rate.part,
                goal: onSite.goal,
                thickness: RateBar.thickness,
                grid: measures.grid,
                rate: row.hours.unit.litRate,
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

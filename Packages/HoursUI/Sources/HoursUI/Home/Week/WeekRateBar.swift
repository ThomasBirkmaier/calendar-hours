import HoursScreen
import SwiftUI

/// The bar below the rate of the week, which gets thicker while days on site are open.
struct WeekRateBar: View {
    /// How much of the bar is filled, or nil when there are no days on site.
    let part: Double?
    /// Where everything stands.
    let measures: HomeMeasures

    private var thickness: Double {
        RateBar.thickness.mixed(with: HomeDesign.Week.openBar, measures.share.part(of: 0...1))
    }

    var body: some View {
        let columns = measures.columns
        Fading(value: part, isInstant: measures.movesDaysOnSite) { part in
            RateBar(part: part, goal: nil, thickness: thickness, grid: measures.grid)
        }
        .opacity(measures.opening.rest(of: HomeDesign.Week.barGoes) * measures.strengthOfBars)
        .fills(measures.bar(at: measures.heights.line, from: columns.share, to: columns.shareEnd))
    }
}

import HoursScreen
import SwiftUI

/// The hours of a month or a year with their target, the bar below them and the target of today.
struct PeriodHours: View {
    /// What the row says.
    let row: PeriodRow
    /// The upper edge of the row.
    let top: Double
    /// Where everything stands.
    let measures: HomeMeasures

    private var columns: Columns { measures.columns }

    var body: some View {
        if row.hours.text != nil {
            HoursText(hours: row.hours, size: size * measures.text)
                .minimumScaleFactor(least)
                .stands(place)
        }
        Fading(value: row.line, isInstant: false) { line in
            HoursBar(line: line, today: row.upToToday?.place, grid: measures.grid)
        }
        .opacity(measures.share.rest(of: HomeDesign.Row.barGoes) * measures.strengthOfBars)
        .fills(
            measures.bar(
                at: top + measures.heights.month.bar,
                from: columns.left,
                to: columns.hours,
            )
        )
        if let today = row.upToToday {
            TargetToday(today: today, top: top, measures: measures)
        }
    }

    /// The size gets smaller as the days on site open.
    private var size: Double {
        let part = measures.share.part(of: HomeDesign.Row.getsSmaller)
        return measures.rowSize * 1.0.mixed(with: HomeDesign.Row.small.upperBound, part)
    }

    /// What the hours can lose of this size so that they fit.
    private var least: Double {
        let small = HomeDesign.Row.small
        let part = measures.share.part(of: HomeDesign.Row.getsSmaller)
        return measures.least(
            HomeDesign.Row.least.mixed(with: small.lowerBound / small.upperBound, part)
        )
    }

    /// The hours go down below the name before they go to its left edge.
    private var place: TextPlace {
        let down = measures.share.part(of: HomeDesign.Row.goesDown)
        let part = HomeDesign.Row.hours.mixed(with: 1, down)
        return TextPlace(
            foot: measures.foot(of: row, in: top) + HomeDesign.Row.below * measures.text * down,
            left: columns.hours - (columns.hours - columns.left) * part,
            right: columns.hours,
            lean: .part(measures.share.rest(of: HomeDesign.Row.getsSmaller)),
        )
    }
}

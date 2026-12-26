import HoursScreen
import SwiftUI

/// The hours of a month or a year with their target, the bar below them and the target of today.
struct PeriodHours: View {
    /// What the row says.
    let row: PeriodRow
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    private var columns: Columns { place.columns }

    var body: some View {
        if row.hours.text != nil {
            HoursText(hours: row.hours, size: size * measures.text)
                .minimumScaleFactor(least)
                .stands(placeOfHours)
        }
        Fading(value: row.line, isInstant: false) { line in
            HoursBar(line: line, today: row.upToToday?.place, grid: measures.grid)
        }
        .opacity(measures.share.rest(of: HomeDesign.Row.barGoes) * measures.strengthOfBars)
        .fills(
            measures.bar(
                at: place.height(of: \.bar),
                from: columns.left,
                to: columns.hours,
            )
        )
        if let today = row.upToToday {
            TargetToday(today: today, place: place, measures: measures)
        }
    }

    /// The size gets smaller as the days on site open.
    private var size: Double {
        let part = measures.share.part(of: HomeDesign.Row.getsSmaller)
        return place.size(of: \.figureSize)
            * 1.0.mixed(with: HomeDesign.Row.small.upperBound, part)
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
    private var placeOfHours: TextPlace {
        let down = measures.share.part(of: HomeDesign.Row.goesDown)
        let part = HomeDesign.Row.hours.mixed(with: 1, down)
        return TextPlace(
            foot: measures.foot(of: row, in: place) + HomeDesign.Row.below * measures.text * down,
            left: columns.hours - (columns.hours - columns.left) * part,
            right: columns.hours,
            lean: .part(measures.share.rest(of: HomeDesign.Row.getsSmaller)),
        )
    }
}

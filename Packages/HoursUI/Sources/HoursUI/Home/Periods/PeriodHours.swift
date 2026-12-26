import HoursScreen
import SwiftUI

/// The hours of a month or a year with their target, the bar below them and the target of today.
struct PeriodHours: View {
    /// What the row says.
    let row: PeriodRow
    /// The part of their size in which the hours have room.
    let part: Double
    /// Where it stands.
    let place: PeriodPlace
    /// Where everything stands.
    let measures: HomeMeasures

    private var columns: Columns { place.columns }

    var body: some View {
        if row.hours.text != nil {
            HoursText(
                hours: row.hours,
                size: size(of: \.figureSize),
                targetSize: size(of: \.targetSize),
            )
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
            TargetToday(
                today: today,
                hasCommute: row.hours.withCommute != nil,
                place: place,
                measures: measures,
            )
        }
    }

    /// What the hours can lose of this size so that they fit.
    private var least: Double {
        let small = HomeDesign.Row.small
        let way = measures.share.part(of: HomeDesign.Row.getsSmaller)
        return measures.least(
            HomeDesign.Row.least.mixed(with: small.lowerBound / small.upperBound, way)
        )
    }

    /// The hours go down below the name before they go to its left edge.
    ///
    /// Where the name stands above them for good, they begin at this edge.
    private var placeOfHours: TextPlace {
        let down = measures.share.part(of: HomeDesign.Row.goesDown)
        let way = HomeDesign.Row.hours.mixed(with: 1, place.space.choosesForms ? 1 : down)
        let foot = measures.foot(of: \.figure, row, in: place)
        return TextPlace(
            foot: foot + HomeDesign.Row.below * measures.text * down,
            left: columns.hours - (columns.hours - columns.left) * way,
            right: columns.hours,
            lean: .part(
                measures.share.rest(of: HomeDesign.Row.getsSmaller) * (1 - place.heights.stacked)
            ),
        )
    }

    /// Returns a size, which gets smaller as the days on site open.
    private func size(of figure: KeyPath<RowHeights, Double>) -> Double {
        let small = measures.share.part(of: HomeDesign.Row.getsSmaller)
        return place.size(of: figure) * measures.text * part
            * 1.0.mixed(with: HomeDesign.Row.small.upperBound, small)
    }
}

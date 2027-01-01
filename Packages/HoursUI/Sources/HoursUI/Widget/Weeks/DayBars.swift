import HoursScreen
import SwiftUI

/// The days beside the large figure: a bar as high as the hours of each day, with its letter below.
struct DayBars: View {
    private typealias Design = WeeksDesign.Day

    /// The days.
    let days: [WidgetPage.DayBar]
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    var body: some View {
        ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
            let left = WeeksDesign.days(days.count, in: measures) + Double(index) * Design.pitch
            bar(of: day, at: left)
            Text(verbatim: day.letter)
                .lettering(
                    Design.letter,
                    day.isToday ? .bold : .regular,
                    day.isToday ? .ink : .soft,
                )
                .stands(
                    TextPlace(
                        foot: WeeksDesign.Head.figure,
                        left: left,
                        right: left + Design.width,
                        lean: .part(1.0.half),
                    )
                )
        }
    }

    @ViewBuilder
    private func bar(of day: WidgetPage.DayBar, at left: Double) -> some View {
        let grid = measures.grid
        if day.height > 0 {
            let foot = grid.edge(near: Design.foot)
            let height = max(day.height * Design.height, Design.least)
            let top = grid.edge(near: Design.foot - height)
            let box = CGRect(
                x: grid.edge(near: left),
                y: top,
                width: grid.width(Design.width),
                height: foot - top,
            )
            DayBlock(
                box: box,
                corner: min(Design.corner, Double(box.height).half),
                isOutline: day.isAtHome && palette.hasMoreContrast,
                color: (day.isAtHome ? WeeksTone.dayAtHome : .day).color(in: palette),
                grid: grid,
            )
            .fills(box)
        } else {
            Circle()
                .fill(palette.color(of: .soft))
                .fills(
                    CGRect(
                        x: left + (Design.width - Design.dot).half,
                        y: Design.foot - Design.dot,
                        width: Design.dot,
                        height: Design.dot,
                    )
                )
        }
    }
}

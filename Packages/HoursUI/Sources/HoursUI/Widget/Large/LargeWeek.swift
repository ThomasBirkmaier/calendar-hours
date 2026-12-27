import HoursScreen
import SwiftUI

/// A week of the large widget, on the glass or in a row of the list.
///
/// It is one view in both places, so that after a tap its days move from one to the other.
struct LargeWeek: View {
    private typealias Glass = LargeDesign.Glass
    private typealias Day = LargeDesign.Day
    private typealias List = LargeDesign.List

    /// The week.
    let week: WidgetPage.Week
    /// Where things stand.
    let measures: WidgetMeasures
    @Environment(\.palette)
    private var palette

    private var isOnGlass: Bool { week.place == .glass }
    private var middle: Double { LargeDesign.middle(of: week.place) }
    private var box: CGRect {
        measures.line(
            at: middle,
            height: isOnGlass ? Day.height : List.day,
            from: isOnGlass ? measures.left : List.left,
            to: measures.right - (isOnGlass ? Glass.rest : List.rest),
        )
    }

    var body: some View {
        Board {
            if let line = week.line {
                WeekLineView(
                    line: line,
                    box: box,
                    look: isOnGlass ? .glass : .list,
                    grid: measures.grid,
                )
                .fills(CGRect(origin: .zero, size: measures.size))
            }
            if isOnGlass {
                today
                if !week.reasons.isEmpty {
                    ReasonText(reasons: week.reasons, size: WidgetDesign.Size.name)
                        .stands(place(Glass.beside, from: box.minX, to: box.maxX, 0))
                }
            } else {
                texts
            }
        }
    }

    /// The mark below the hours of today.
    @ViewBuilder
    private var today: some View {
        if let block = week.line?.blocks.first(where: \.isToday) {
            let place = box.minX + box.width * (block.start + block.length.half)
            Rectangle()
                .fill(palette.color(of: .now))
                .fills(
                    measures.grid.level(
                        box.maxY + Day.mark,
                        from: place - Day.markWidth.half,
                        to: place + Day.markWidth.half,
                        width: LineWidth.now,
                    )
                )
        }
    }

    /// What stands beside the days in the list, or in their place.
    @ViewBuilder
    private var texts: some View {
        Text(verbatim: week.label)
            .lettering(
                WidgetDesign.Size.note,
                week.isNow ? .semibold : .medium,
                week.isNow ? .now : .soft,
            )
            .minimumScaleFactor(WidgetDesign.Small.least)
            .stands(place(List.foot, from: measures.left, to: box.minX - List.gap, 0))
        if week.reasons.isEmpty {
            Text(verbatim: week.hours.text ?? "")
                .lettering(WidgetDesign.Size.note, .medium, .soft)
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(place(List.foot, from: box.maxX + List.gap, to: measures.right, 1))
        } else {
            ReasonText(reasons: week.reasons, size: WidgetDesign.Size.note)
                .stands(place(List.foot, from: box.minX, to: measures.right, 0))
        }
    }

    private func place(
        _ foot: Double,
        from left: Double,
        to right: Double,
        _ lean: Double,
    ) -> TextPlace {
        TextPlace(foot: middle + foot, left: left, right: right, lean: .part(lean))
    }
}

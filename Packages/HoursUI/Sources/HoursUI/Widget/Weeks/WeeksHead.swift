import HoursScreen
import SwiftUI

/// The week that is read, above the columns: its name, its attendance rate, its hours as one large
/// figure, and its days.
struct WeeksHead: View {
    private typealias Design = WeeksDesign.Head

    /// The words and the figures.
    let glass: WidgetPage.Glass
    /// The days beside the figure, or none.
    let days: [WidgetPage.DayBar]
    /// Why the week is off as a whole, which stands in the place of the days, or nothing.
    let reasons: [String]
    /// Why figures are absent, or nil.
    let note: WidgetPage.Note?
    /// Where things stand.
    let measures: WidgetMeasures

    var body: some View {
        ViewThatFits(in: .horizontal) {
            line(Design.title)
            line(Design.smallerTitle)
            line(Design.leastTitle)
        }
        .minimumScaleFactor(WidgetDesign.Small.least)
        .stands(place(Design.name, from: measures.left, to: measures.right, 0))
        WidgetFigure(
            text: glass.hours.text ?? "",
            number: glass.hours.actualNumber,
            unit: glass.hours.behindActual,
            isFaint: glass.hours.tone == .soft,
            look: .weeks,
        )
        .stands(place(Design.figure, from: measures.left - Design.over, to: figureEnd, 0))
        DayBars(days: days, measures: measures)
        if !reasons.isEmpty {
            ReasonText(reasons: reasons, size: WidgetDesign.Size.name)
                .stands(place(Design.figure, from: figureEnd, to: measures.right, 1))
        }
    }

    /// Where the room of the large figure ends: before the days, or in the middle before a reason.
    private var figureEnd: Double {
        guard reasons.isEmpty else { return (measures.left + measures.right).half }
        guard !days.isEmpty else { return measures.right }
        return WeeksDesign.days(days.count, in: measures) - WeeksDesign.Day.gap
    }

    /// The first line in one size: the name of the week with its dates, and the attendance rate.
    private func line(_ size: Double) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: glass.name.title).lettering(size, .semibold, .ink)
            Text(verbatim: glass.subtitle).lettering(size, .regular, .soft)
                .padding(.leading, Design.gap)
            Spacer(minLength: Design.gap)
            rate(size)
        }
    }

    /// The attendance rate, or in its place why figures are absent.
    @ViewBuilder
    private func rate(_ size: Double) -> some View {
        if let note {
            Text(verbatim: note.short).lettering(size, .regular, .soft)
        } else if let unit = glass.rateUnit, let percent = glass.onSite?.rate.percent.text {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(verbatim: percent)
                    .lettering(
                        size,
                        .semibold,
                        glass.onSite?.rate.percent.content == nil ? .soft : .ink,
                    )
                Text(verbatim: " " + unit).lettering(size, .regular, .soft)
            }
        }
    }

    private func place(
        _ foot: Double,
        from left: Double,
        to right: Double,
        _ lean: Double,
    ) -> TextPlace {
        TextPlace(foot: foot, left: left, right: right, lean: .part(lean))
    }
}

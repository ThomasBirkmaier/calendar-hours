import HoursScreen
import SwiftUI

/// What stands on the glass of the large widget around the days of its week.
struct GlassTexts: View {
    private typealias Design = LargeDesign.Glass

    /// The words and the figures.
    let glass: WidgetPage.Glass
    /// The week with its days.
    let week: WidgetPage.Week
    /// Why figures are absent, or nil.
    let note: WidgetPage.Note?
    /// Where things stand.
    let measures: WidgetMeasures

    /// Whether days on site have a figure here.
    private var hasRate: Bool { glass.rateTitle != nil }

    var body: some View {
        name
        WidgetFigure(
            text: glass.hours.text ?? "",
            number: glass.hours.actualNumber,
            unit: glass.hours.behindActual,
            isFaint: glass.hours.tone == .soft,
            look: .hours,
        )
        .stands(
            place(
                Design.figure,
                0,
                from: measures.left - WidgetDesign.Small.over,
                to: hasRate ? measures.right - Design.rate : measures.right,
            )
        )
        if let title = glass.rateTitle, let onSite = glass.onSite { rate(onSite, title) }
        lastLine
        besideDays
    }

    /// The name of the week with its dates, or with the age of the figures.
    private var name: some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.gap) {
            Text(verbatim: glass.name.title).lettering(Design.title, .semibold, .ink)
            Text(verbatim: glass.subtitle).lettering(Design.title, .regular, .soft)
        }
        .minimumScaleFactor(WidgetDesign.Small.least)
        .stands(
            place(
                Design.name,
                0,
                to: hasRate ? measures.right - Design.rateTitle : measures.right,
            )
        )
    }

    /// The time with the commute, and at the end of its line why something is absent or off.
    private var lastLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: Design.gap) {
            Text(verbatim: glass.hours.withCommute ?? "")
                .lettering(WidgetDesign.Size.note, .regular, .soft)
                .layoutPriority(1)
            Group {
                if let note {
                    Text(verbatim: note.text)
                        .lettering(WidgetDesign.Size.note, .regular, .soft)
                        .minimumScaleFactor(WidgetDesign.Small.least)
                } else if week.reasons.isEmpty, !glass.reasons.isEmpty {
                    ReasonText(reasons: glass.reasons, size: WidgetDesign.Size.note)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .stands(place(Design.foot, 0))
    }

    /// Behind the days the difference to the target, and below an empty line that there is nothing.
    @ViewBuilder
    private var besideDays: some View {
        if let difference = glass.difference {
            let end = max(week.line?.filled ?? 0, week.line?.target ?? 0)
            let days = measures.right - Design.rest - measures.left
            Text(verbatim: difference)
                .lettering(WidgetDesign.Size.name, .regular, .soft)
                .minimumScaleFactor(WidgetDesign.Small.least)
                .stands(
                    place(
                        LargeDesign.Day.middle + Design.beside,
                        1,
                        from: measures.left + days * end,
                    )
                )
        }
        if let nothing = glass.nothing {
            Text(verbatim: nothing)
                .lettering(WidgetDesign.Size.note, .regular, .soft)
                .stands(place(LargeDesign.Day.middle + Design.below, 0))
        }
    }

    @ViewBuilder
    private func rate(_ onSite: OnSiteFigures, _ title: String) -> some View {
        Text(verbatim: title)
            .lettering(WidgetDesign.Size.name, .regular, .soft)
            .stands(place(Design.name, 1, from: measures.right - Design.rateTitle))
        WidgetFigure(
            text: onSite.rate.percent.text ?? "",
            number: onSite.rate.part,
            unit: nil,
            isFaint: onSite.rate.percent.content == nil,
            look: .rate,
        )
        .stands(place(Design.figure, 1, from: measures.right - Design.rate))
    }

    /// Returns a place that leaves a part of its room free on its left.
    private func place(
        _ foot: Double,
        _ lean: Double,
        from left: Double? = nil,
        to right: Double? = nil,
    ) -> TextPlace {
        TextPlace(
            foot: foot,
            left: left ?? measures.left,
            right: right ?? measures.right,
            lean: .part(lean),
        )
    }
}

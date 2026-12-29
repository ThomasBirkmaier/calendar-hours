import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI

/// Everything above the strip that is only looked at.
struct HomePicture: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The days of the week and the places of their texts.
    let week: WeekDrawing
    /// The line between two leaves, and those around what is open.
    let frames: [Mark]
    /// Whether nothing is open.
    let isAtRest: Bool
    /// The days on site beside the hours, also while they go, or nil when there are none.
    let onSite: OnSiteColumn?
    /// The length of the period whose days on site are open, or of the last ones that were.
    let daysOnSite: Period.Unit?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Measures the drawing, or nil.
    let meter: StripMeter?
    @Environment(\.light)
    private var light

    private var isBesideRate: Bool { daysOnSite == .week }
    private var whole: CGRect { measures.whole }
    private var head: Double { measures.hasTitleBar ? WeekMarks.aboveWindow : 0 }

    var body: some View {
        Board {
            Hairlines(
                hasRate: onSite != nil,
                others: figures.seenOthers,
                hasKey: figures.dayKey != nil,
                measures: measures,
            )
            if !measures.hasTitleBar {
                WeekName(
                    name: figures.week.name,
                    isBesideRate: isBesideRate,
                    measures: measures,
                )
            }
            WeekHours(week: figures.week, isAtRest: isAtRest, measures: measures)
            WeekDifference(text: figures.week.difference.content?.text, measures: measures)
            WeekNoteText(note: figures.week.note, place: week.note)
            days
            weekRate
            row(.month, figures.month, onSite?.month, at: measures.month)
            row(.year, figures.year, onSite?.year, at: measures.year)
            WithCommute(
                text: figures.week.hours.withCommute,
                place: measures.commute,
                columns: measures.columns,
                footOfName: nil,
            )
            withCommute(figures.month.hours, at: measures.month)
            withCommute(figures.year.hours, at: measures.year)
            WeekMarks(marks: week.marks, frames: frames, head: head, meter: meter)
                .fills(CGRect(x: 0, y: -head, width: whole.width, height: whole.height + head))
        }
    }

    /// The days on site of the week, which fade in their place where they do not leave the screen.
    @ViewBuilder
    private var weekRate: some View {
        if let onSite {
            WeekRate(
                title: onSite.title,
                onSite: onSite.week,
                isOpen: isBesideRate,
                measures: measures,
            )
            .opacity(measures.columns.seen * light[.rates])
        }
        WeekRateBar(part: onSite?.week.rate.part, measures: measures)
            .opacity(measures.columns.seen)
    }

    /// The texts of the days of the opened week.
    @ViewBuilder
    private var days: some View {
        let known = figures.week.days.content ?? []
        ForEach(week.rows) { place in
            if let day = known.first(where: { $0.id == place.id }) {
                DayTexts(day: day, place: place)
            }
        }
    }

    /// Returns the time with the commute below the hours of a month or a year.
    private func withCommute(_ hours: HoursFigure, at place: PeriodPlace) -> some View {
        WithCommute(
            text: hours.withCommute,
            place: place.commute,
            columns: place.columns,
            footOfName: place.height(of: \.note),
        )
    }

    /// Returns the row of the month or the year with its days on site.
    private func row(
        _ unit: Period.Unit,
        _ row: PeriodRow,
        _ rate: OnSiteFigures?,
        at place: PeriodPlace,
    ) -> some View {
        PeriodRowView(
            row: row,
            onSite: rate,
            hasSign: daysOnSite == unit,
            place: place,
            measures: measures,
            widths: widths,
        )
    }
}

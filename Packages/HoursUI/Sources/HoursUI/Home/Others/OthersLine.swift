import HoursScreen
import SwiftUI

/// The other calendars side by side, as many as fit.
struct OthersLine: View {
    private static let least = 2

    /// The calendars.
    let others: OtherCalendars
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    /// The lines that can be shown.
    ///
    /// Two calendars always stand there, if need be with short names.
    private var lines: [OtherCalendars.Line] {
        others.lines.filter { $0.figures.count >= min(Self.least, others.all.count) }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(lines, id: \.figures.count) { line in
                WidestLayout {
                    row(line) { widest($0) }
                        .hidden()
                    row(line) { $0.hours.text ?? "" }
                }
            }
        }
        .modifier(ListedBy(time: .line, isListed: measures.isListed, belongsToList: false))
        .opacity(measures.strengthOfOthers)
        .allowsHitTesting(!measures.isListed)
        .fills(
            measures.box(
                from: measures.columns.left,
                to: measures.width - HomeMeasures.side,
                top: measures.heights.others,
                foot: measures.heights.strip,
            )
        )
    }

    /// Returns a line with the hours in one of two forms.
    private func row(
        _ line: OtherCalendars.Line,
        hours: @escaping (OtherCalendarFigure) -> String,
    ) -> some View {
        OthersRow(name: others.name.title, line: line, hours: hours, take: take)
    }

    /// Returns the hours of a calendar with the width that is kept free for them.
    private func widest(_ figure: OtherCalendarFigure) -> String {
        let hours = figure.hours.text ?? ""
        return hours.count > others.widestHours.count ? hours : others.widestHours
    }
}

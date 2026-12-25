import HoursScreen
import SwiftUI

/// The other calendars side by side, as many as fit.
struct OthersLine: View {
    private static let least = 2

    /// The calendars, or nil while nothing is seen of them.
    let others: OtherCalendars?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        ZStack {
            // It comes unseen, and then all of this gets its strength.
            if let others { widestLine(of: others).transition(.identity) }
        }
        .modifier(ListedBy(time: .line, isListed: measures.isListed, belongsToList: false))
        .opacity(measures.strengthOfOthers)
        .allowsHitTesting(!measures.isListed)
        .fills(measures.boxOfLine)
    }

    /// Returns the line with the most calendars that fit.
    ///
    /// Two of them always stand there, if need be with short names.
    private func widestLine(of known: OtherCalendars) -> some View {
        let count = min(Self.least, known.all.count)
        let lines = known.lines.filter { $0.figures.count >= count }
        return ViewThatFits(in: .horizontal) {
            ForEach(lines, id: \.figures.count) { line in
                WidestLayout {
                    row(line, known) { widest($0, known.widestHours) }
                        .hidden()
                    row(line, known) { $0.hours.text ?? "" }
                }
            }
        }
    }

    /// Returns a line with the hours in one of two forms.
    private func row(
        _ line: OtherCalendars.Line,
        _ known: OtherCalendars,
        hours: @escaping (OtherCalendarFigure) -> String,
    ) -> some View {
        OthersRow(name: known.name.title, line: line, hours: hours, take: take)
    }

    /// Returns the hours of a calendar with the width that is kept free for them.
    private func widest(_ figure: OtherCalendarFigure, _ widestHours: String) -> String {
        let hours = figure.hours.text ?? ""
        return hours.count > widestHours.count ? hours : widestHours
    }
}

import HoursCore
import HoursScreen
import SwiftUI

/// The names of the week, the month and the year under the cursor.
struct NamesView: View {
    private static let margin = 20.0

    /// The session whose weeks are named.
    let session: Session
    /// The moment that the frame shows.
    let moment: Date

    var body: some View {
        let heights = session.screen.room.heights(session.screen.pose(at: moment))
        ZStack(alignment: .topLeading) {
            let week = name(of: .week)
            HStack(alignment: .firstTextBaseline) {
                Text(week.title).font(.headline).accessibilityIdentifier("week")
                Text(week.dates ?? "").foregroundStyle(.secondary).accessibilityIdentifier("dates")
            }
            .offset(y: heights.line)
            Text(name(of: .month).title).accessibilityIdentifier("month").offset(y: heights.month)
            Text(name(of: .year).title)
                .accessibilityIdentifier("year")
                .offset(y: heights.month + heights.row)
        }
        .monospacedDigit()
        .padding(.leading, Self.margin)
    }

    private func name(of unit: Period.Unit) -> PeriodName {
        session.name(of: session.screen.period(unit, at: moment))
    }
}

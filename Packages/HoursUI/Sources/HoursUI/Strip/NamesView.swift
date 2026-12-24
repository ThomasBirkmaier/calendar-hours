import HoursScreen
import SwiftUI

/// The names of the week, the month and the year under the cursor.
struct NamesView: View {
    /// The session whose weeks are named.
    let session: Session
    /// The moment that the frame shows.
    let moment: Date

    var body: some View {
        if let figures = session.figures(at: moment) {
            let pose = session.screen.pose(at: moment)
            let heights = session.screen.room.heights(pose)
            ZStack(alignment: .topLeading) {
                let week = figures.week.name
                HStack(alignment: .firstTextBaseline) {
                    Text(week.title).font(.headline).accessibilityIdentifier("week")
                    Text(week.dates ?? "")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("dates")
                }
                .offset(y: heights.line)
                Text(figures.month.name.title)
                    .accessibilityIdentifier("month")
                    .offset(y: heights.month)
                Text(figures.year.name.title)
                    .accessibilityIdentifier("year")
                    .offset(y: heights.month + heights.row)
            }
            .monospacedDigit()
            .padding(.leading, session.screen.room.columns(pose).left)
        }
    }
}

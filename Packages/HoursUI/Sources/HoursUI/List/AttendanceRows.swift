import HoursScreen
import SwiftUI

/// The days behind an open rate in the list.
struct AttendanceRows: View {
    /// The days.
    let days: [AttendanceDay]
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(days) { day in
                ListButton(spoken: day.spoken, step: day.step, take: take) {
                    ListRow(
                        name: day.name,
                        value: day.dayOff?.title ?? day.kind,
                        isStrong: day.isToday,
                    )
                }
            }
        }
        .padding(.leading, ListDesign.inset)
    }
}

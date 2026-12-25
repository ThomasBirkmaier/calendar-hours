import HoursScreen
import SwiftUI

/// What a tap on a day of the opened week shows: its sheet, and nothing of what that covers in
/// part.
struct DayLayer: View {
    /// The day that is open, or nil.
    let day: OpenDay?
    /// The marks of the week.
    let marks: [Mark]
    /// Does what a tap asks for.
    let take: (Step) -> Void
    @Environment(\.palette)
    private var palette

    var body: some View {
        ZStack {
            Board {
                ForEach(day?.covered ?? []) { covered in
                    palette.ground
                        .transition(.opacity)
                        .fills(covered.box)
                }
            }
            .allowsHitTesting(false)
            if let day {
                DaySheetView(day: day, marks: marks, take: take)
                    .transition(
                        SheetTransition(
                            row: CGRect(day.place.box),
                            sheet: CGRect(day.sheet.frame),
                        )
                    )
            }
        }
        .animation(.calm(Springs.sheet), value: day?.row.id)
    }
}

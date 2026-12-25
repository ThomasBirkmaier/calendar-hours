import HoursScreen
import SwiftUI

/// What stands on the sheet of a day: the row of the day as it was, and all of its events.
struct DaySheetView: View {
    /// The day.
    let day: OpenDay
    /// The marks of the week.
    let marks: [Mark]
    /// Does what a tap asks for.
    let take: (Step) -> Void

    var body: some View {
        let row = CGRect(day.place.box)
        Board {
            Button {
                take(day.row.step)
            } label: {
                Color.clear
            }
            .buttonStyle(PressStyle())
            .fills(row)
            Board {
                RowMarks(marks: marks, box: row).fills(row)
                DayTexts(day: day.row, place: day.place)
            }
            .allowsHitTesting(false)
            .id(day.row.id)
            .transition(FadeTransition())
            .fills(CGRect(origin: .zero, size: CGSize(width: row.maxX, height: row.maxY)))
            SheetEvents(day: day)
                .id(day.row.id)
                .transition(FadeTransition())
                .fills(CGRect(day.sheet.events))
        }
    }
}

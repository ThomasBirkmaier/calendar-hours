import HoursScreen
import SwiftUI

/// The words below the line of a week without any events.
struct WeekNoteText: View {
    /// What stands below the line, or nil.
    let note: WeekPage.Note?
    /// Where everything stands.
    let measures: HomeMeasures

    var body: some View {
        if case .empty(let text) = note {
            Text(verbatim: text)
                .lettering(HomeDesign.Size.small, .regular, .soft)
                .opacity(
                    measures.opening.rest(of: HomeDesign.Week.noteGoes) * measures.strengthOfNotes
                )
                .stands(
                    TextPlace(
                        foot: measures.heights.line + HomeDesign.Week.note * measures.text,
                        left: measures.columns.left,
                        right: measures.columns.hours,
                        lean: .part(0),
                    )
                )
        }
    }
}

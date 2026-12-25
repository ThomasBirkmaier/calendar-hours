import HoursScreen
import SwiftUI

/// What stands below the figures of a week: which days are off and why, or that nothing is planned.
struct NoteLines: View {
    /// What there is to say, or nil.
    let note: WeekPage.Note?

    var body: some View {
        switch note {
        case .daysOff(let lines):
            // Nothing else in the list says which days they are, so the whole sentence stands here.
            ForEach(lines.first?.daysOff ?? []) { daysOff in
                Text(verbatim: daysOff.spoken).listText(.subheadline, .regular, .soft)
            }
        case .empty(let text): Text(verbatim: text).listText(.subheadline, .regular, .soft)
        case .cause, nil: EmptyView()
        }
    }
}

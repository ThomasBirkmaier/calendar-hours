import HoursScreen
import SwiftUI

/// The reasons for days off, or the words of a week without any events.
///
/// They stand below the line of the week, or above its days while it is open. `CauseRow` has the
/// note about a cause.
struct WeekNoteText: View {
    /// What the week says.
    let note: WeekPage.Note?
    /// Where it stands, or nil when it is not seen.
    let place: NotePlace?

    private var texts: [String] {
        switch note {
        case .daysOff(let lines):
            place.map { lines[$0.line] }
                .map { line in
                    line.daysOff.map(\.reason.title) + [line.rest?.text].compactMap(\.self)
                } ?? []
        case .empty(let text): [text]
        case .cause, nil: []
        }
    }

    var body: some View {
        if let place {
            ForEach(Array(zip(texts, place.texts).enumerated()), id: \.offset) { _, pair in
                AnchoredText(text: pair.0, anchor: pair.1.place, width: pair.1.width)
            }
        }
    }
}

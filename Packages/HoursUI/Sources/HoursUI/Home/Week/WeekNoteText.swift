import HoursScreen
import SwiftUI

/// The reasons for days off, or the words of a week without any events.
///
/// They stand below the line of the week, or above its days while it is open.
struct WeekNoteText: View {
    /// What the week says, or nil.
    let note: WeekPage.Note?
    /// Where it stands, or nil when it is not seen.
    let place: NotePlace?

    var body: some View {
        if let note, let place {
            let texts = Array(zip(note.texts(in: place.line), place.texts))
            ForEach(texts.indices, id: \.self) { index in
                let (text, room) = texts[index]
                AnchoredText(text: text, anchor: room.place, width: room.width)
            }
        }
    }
}

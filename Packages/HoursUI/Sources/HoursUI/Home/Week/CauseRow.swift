import HoursScreen
import SwiftUI

/// Why figures of the week are absent, and the word that leads to them.
struct CauseRow: View {
    /// How long it takes to come and to go, in seconds.
    private static let comes = 0.25
    private static let goes = 0.1
    /// What is left of the size of the cause at the least, so that it is never cut.
    private static let least = 0.9

    /// What stands below the line, or nil.
    let note: WeekPage.Note?
    /// Where it stands, or nil when it is not seen.
    let place: NotePlace?
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    private var cause: CauseText? { if case .cause(let cause) = note { cause } else { nil } }
    private var isSeen: Bool { cause != nil && place != nil }

    var body: some View {
        Board {
            if let cause, let place, let room = place.texts.first {
                AnchoredText(
                    text: cause.title,
                    anchor: room.place,
                    width: room.width,
                )
                .minimumScaleFactor(Self.least)
                .transition(.opacity)
                if let word = place.word, let tap = cause.button.tap {
                    button(cause.button.text, at: word) { take(tap) }
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeOut(duration: isSeen ? Self.comes : Self.goes), value: isSeen)
    }

    /// Returns the framed word, whose line ends where its frame does.
    private func button(
        _ text: String,
        at word: NotePlace.Word,
        _ act: @escaping () -> Void,
    ) -> some View {
        let (frame, box) = (word.frame, word.box)
        return Button(text, action: act)
            .buttonStyle(
                FramedWordStyle(
                    size: HomeDesign.Size.small,
                    look: .closed,
                    isLight: false,
                    isFrameApart: false,
                    reach: CGSize(width: frame.left - box.left, height: frame.top - box.top),
                )
            )
            .answersKeys(cause?.button.tap, isSeen: true, act)
            .fixedSize()
            .opacity(word.place.opacity)
            .stands(
                TextPlace(
                    foot: word.place.spot.top,
                    left: frame.left,
                    right: frame.right,
                    lean: .part(1),
                )
            )
    }
}

import HoursScreen
import SwiftUI

/// Why figures of the week are absent, and the word that leads to them.
struct CauseRow: View {
    private static let gap = 8.0
    /// How much wider and higher than its line the box of the word is.
    private static let wider = 4.0
    private static let higher = 10.0
    /// How long it takes to come and to go, in seconds.
    private static let comes = 0.25
    private static let goes = 0.1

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
            if let cause, let room = place?.texts.first {
                row(cause, room.place)
                    .opacity(room.place.opacity)
                    .stands(TextPlace(room.place, width: room.width))
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: isSeen ? Self.comes : Self.goes), value: isSeen)
    }

    private func row(_ cause: CauseText, _ anchor: TextAnchor) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            Text(verbatim: cause.title)
                .modifier(AnchorLettering(anchor: anchor))
            Spacer(minLength: 0)
            if let tap = cause.button.tap {
                Button(cause.button.text) { take(tap) }
                    .buttonStyle(
                        FramedWordStyle(
                            size: HomeDesign.Size.small,
                            look: .closed,
                            reach: CGSize(width: Self.wider, height: Self.higher),
                        )
                    )
                    .fixedSize()
            }
        }
    }
}

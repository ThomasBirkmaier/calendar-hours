import HoursScreen
import SwiftUI

/// Why figures of the week are absent, and the word that leads to them.
struct CauseRow: View {
    private static let height = 44.0
    /// From the middle of the line of the week to the row.
    private static let head = 8.0
    private static let gap = 8.0
    /// How long it takes to come and to go, in seconds.
    private static let comes = 0.25
    private static let goes = 0.1

    /// What stands below the line, or nil.
    let note: WeekPage.Note?
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    /// With the week open and in the settings, the row has no room.
    private var isSeen: Bool { measures.opening <= 0 && measures.settings <= 0 }

    var body: some View {
        if case .cause(let cause) = note {
            HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
                Text(verbatim: cause.title)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                Spacer(minLength: 0)
                if let tap = cause.button.tap {
                    Button(cause.button.text) { take(tap) }.buttonStyle(FramedWordStyle())
                }
            }
            .frame(maxHeight: .infinity)
            .opacity(isSeen ? 1 : 0)
            .animation(.easeOut(duration: isSeen ? Self.comes : Self.goes), value: isSeen)
            .allowsHitTesting(isSeen)
            .fills(box)
        }
    }

    private var box: CGRect {
        let top = measures.heights.line + Self.head
        return measures.box(
            from: measures.columns.left,
            to: measures.columns.right,
            top: top,
            foot: top + Self.height * measures.text,
        )
    }
}

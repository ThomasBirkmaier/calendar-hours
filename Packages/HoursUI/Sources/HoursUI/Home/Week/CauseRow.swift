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
    /// Where everything stands.
    let measures: HomeMeasures
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    /// The cause as long as it has room, which it has neither beside the open week nor in the
    /// settings.
    private var cause: CauseText? {
        guard case .cause(let cause) = note, measures.opening <= 0, measures.settings <= 0 else {
            return nil
        }
        return cause
    }

    var body: some View {
        ZStack {
            if let cause { row(cause).transition(.opacity) }
        }
        .animation(.easeOut(duration: cause == nil ? Self.goes : Self.comes), value: cause == nil)
        .fills(measures.boxOfCause)
    }

    private func row(_ cause: CauseText) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Self.gap) {
            Text(verbatim: cause.title)
                .lettering(HomeDesign.Size.small, .regular, .soft)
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
        .frame(maxHeight: .infinity)
    }
}

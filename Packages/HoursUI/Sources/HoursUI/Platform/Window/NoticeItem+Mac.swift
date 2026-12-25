#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What the app has to say, in the bar of the window in the place of “Today”.
    struct NoticeItem: View {
        private typealias Notes = GlassDesign.Notes

        /// From line to line when there are many notices, closer than on an iPhone.
        private static let closeLine = 15.0
        /// The height in which a click finds a question that stands alone, which is that of the
        /// buttons beside it, and the one of its box below others.
        private static let bar = 36.0
        private static let box = 19.0
        /// What the hairline around a question leaves free above and below the words there.
        private static let air = 1.5

        /// What has to be said, one below the other.
        let notices: [Notice]
        /// Does what a click asks for.
        let take: (Tap) -> Void

        private var isAlone: Bool { notices.count == 1 }
        private var height: Double { notices.count < Notes.many ? Notes.line : Self.closeLine }

        var body: some View {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(notices) { notice in
                    row(notice.words)
                        .accessibilityLabel(Text(verbatim: notice.words.spoken))
                        .transition(.opacity)
                }
            }
            .fixedSize()
            .animation(.easeInOut(duration: GlassDesign.fade), value: notices)
            // The bar lies outside of the content, which has a look of its own.
            .modifier(Look())
        }

        @ViewBuilder
        private func row(_ words: TapText) -> some View {
            if let tap = words.tap {
                Button(words.text) { take(tap) }
                    .buttonStyle(
                        NoticeWordStyle(
                            height: isAlone ? Self.bar : Self.box,
                            air: isAlone ? HairFrame.head : Self.air,
                        )
                    )
            } else {
                Text(verbatim: words.text)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .frame(height: height)
            }
        }
    }
#endif

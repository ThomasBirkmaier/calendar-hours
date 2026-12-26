#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What the app has to say, in the bar of the window in the place of “Today”.
    struct NoticeItem: View {
        /// The height in which a click finds a question that stands alone, which is that of the
        /// buttons beside it.
        private static let bar = 36.0
        /// The height of the words of a question.
        private static let letters = 16.0

        /// What has to be said, one below the other.
        let rows: [NoticeRow]
        /// Does what a click asks for.
        let take: (Tap) -> Void

        var body: some View {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(rows) { row in
                    text(of: row)
                        .accessibilityLabel(Text(verbatim: row.notice.words.spoken))
                        .transition(.opacity)
                }
            }
            .fixedSize()
            .animation(.easeInOut(duration: GlassDesign.fade), value: rows)
            // The bar lies outside of the content, which has a look of its own.
            .modifier(Look())
        }

        @ViewBuilder
        private func text(of row: NoticeRow) -> some View {
            let words = row.notice.words
            if let tap = words.tap {
                Button(words.text) { take(tap) }
                    .buttonStyle(
                        NoticeWordStyle(
                            height: rows.count > 1 ? row.height : Self.bar,
                            air: (row.height - Self.letters).half,
                        )
                    )
            } else {
                Text(verbatim: words.text)
                    .lettering(HomeDesign.Size.note, .regular, .soft)
                    .frame(height: row.height)
            }
        }
    }
#endif

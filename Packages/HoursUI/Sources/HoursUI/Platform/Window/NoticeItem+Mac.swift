#if os(macOS)
    import HoursScreen
    import SwiftUI

    /// What the app has to say, in the bar of the window in the place of “Today”.
    struct NoticeItem: View {
        /// From line to line, and closer from this number of notices on.
        private static let line = 17.0
        private static let closeLine = 15.0
        private static let many = 3
        /// The height in which a click finds a question that stands alone, and the one of its box
        /// below others.
        private static let bar = 36.0
        private static let box = 19.0
        /// What the hairline around a question leaves free above and below the words there.
        private static let air = 1.5

        /// What has to be said, one below the other.
        let notices: [Notice]
        /// Does what a click asks for.
        let take: (Tap) -> Void
        @Environment(\.palette)
        private var palette

        private var isAlone: Bool { notices.count == 1 }
        private var height: Double { notices.count < Self.many ? Self.line : Self.closeLine }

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
                    .font(.system(size: HomeDesign.Size.note))
                    .foregroundStyle(palette.color(of: .soft))
                    .lineLimit(1)
                    .frame(height: height)
            }
        }
    }
#endif

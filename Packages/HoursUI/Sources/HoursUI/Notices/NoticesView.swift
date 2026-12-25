import HoursScreen
import SwiftUI

/// What the app says although the figures are there, one below the other in the middle of its box.
///
/// Only a question can be tapped, and in its whole row.
struct NoticesView: View {
    private typealias Design = GlassDesign.Notes

    /// What has to be said, mostly nothing.
    let notices: [Notice]
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.palette)
    private var palette

    /// The height of a line.
    private var line: Double { notices.count < Design.many ? Design.line : Design.closeLine }
    /// The height of a question, whose hairline leaves the line above it free.
    private var question: Double { line + HairFrame.head + HairFrame.head }
    /// The height in which a finger finds a question, less when others stand above it.
    private var touch: Double {
        max(question, Design.box - line * Double(notices.count - 1))
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(notices) { notice in
                row(notice.words)
                    .frame(height: notice.words.tap == nil ? line : question)
                    .accessibilityLabel(Text(verbatim: notice.words.spoken))
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut(duration: GlassDesign.fade), value: notices)
    }

    @ViewBuilder
    private func row(_ words: TapText) -> some View {
        if let tap = words.tap {
            Button(words.text) { take(tap) }
                .buttonStyle(NoticeWordStyle(height: touch, air: HairFrame.head))
        } else {
            Text(verbatim: words.text)
                .font(.system(size: HomeDesign.Size.note))
                .foregroundStyle(palette.color(of: .soft))
                .lineLimit(1)
                .allowsHitTesting(false)
        }
    }
}

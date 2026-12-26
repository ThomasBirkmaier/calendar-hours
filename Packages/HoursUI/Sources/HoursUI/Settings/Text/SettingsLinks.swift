import HoursScreen
import SwiftUI

/// The last line of the settings, which also stands on the page without calendar access: words that
/// change no value and so have no frame.
///
/// They stand below each other where they do not fit side by side.
struct SettingsLinks: View {
    private typealias Design = SettingsDesign.Links

    /// The words from the left to the right.
    let links: [TapText]
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Design.gap) { words }
            VStack(alignment: .leading, spacing: 0) { words }
        }
        // Their boxes would take all the height that a page has left.
        .fixedSize(horizontal: false, vertical: true)
    }

    private var words: some View {
        ForEach(links, id: \.text) { link in
            if let tap = link.tap { button(link, tap) }
        }
    }

    private func button(_ link: TapText, _ tap: Tap) -> some View {
        Button {
            take(tap)
        } label: {
            Text(verbatim: link.text)
                .lettering(sizes.evidence, .semibold, .soft)
                .frame(minHeight: sizes.links * scale)
                .padding(.horizontal, Design.over)
        }
        .buttonStyle(PressStyle())
        .answersKeys(tap, isSeen: true) { take(tap) }
        .padding(.horizontal, -Design.over)
        .accessibilityLabel(Text(verbatim: link.spoken))
        // The first one leaves the app, as a link does.
        .accessibilityAddTraits(tap == .privacyPolicy ? .isLink : [])
        .accessibilityRemoveTraits(tap == .privacyPolicy ? .isButton : [])
    }
}

import HoursScreen
import SwiftUI

/// What stands on the screen without access to the calendars: an empty week, why nothing else is
/// there, the button that leads to the figures, and what the settings end with.
struct NoAccessView: View {
    /// What the page says.
    let page: NoAccessPage
    /// The box for the notices at the foot, or nil when the text is too large for anything but a
    /// list.
    let foot: CGRect?
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var width = 0.0
    @State
    private var isThere = false

    var body: some View {
        content
            .opacity(isThere ? 1 : 0)
            .animation(.easeOut(duration: AccessDesign.comes), value: isThere)
            .onGeometryChange(for: CGSize.self, of: \.size) { width = $0.width }
            .onAppear { isThere = true }
    }

    /// The whole page, as it is once it has come.
    var content: some View {
        ViewThatFits(in: .vertical) {
            column
            ScrollView { column }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.bottom, width * AccessDesign.free)
        .overlay {
            if let foot { FootNotices(notices: page.notices, box: foot, take: take) }
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            EmptyWeek()
            AccessText(cause: page.cause)
                .padding(.horizontal, AccessDesign.left)
            if let tap = page.cause.button.tap {
                Button(page.cause.button.text) { take(tap) }
                    .buttonStyle(FilledButtonStyle())
                    .answersKeys(tap, isSeen: true) { take(tap) }
                    .accessibilityIdentifier("access")
                    .padding(.horizontal, AccessDesign.left)
                    .padding(.top, AccessDesign.Button.head)
            }
            SettingsLinks(links: page.links, take: take)
                // Large words wrap here as they do in the list.
                .environment(\.isList, foot == nil)
                .padding(.horizontal, AccessDesign.left)
                .padding(.top, AccessDesign.Button.foot)
            if foot == nil, !page.notices.isEmpty {
                NoticeLines(notices: page.notices, take: take)
                    .padding(.horizontal, AccessDesign.left)
            }
        }
    }
}

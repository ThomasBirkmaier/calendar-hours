import HoursScreen
import SwiftUI

/// What stands on the screen without access to the calendars: an empty week, why nothing else is
/// there, the button that leads to the figures, and what the settings end with.
struct NoAccessView: View {
    /// What the page says.
    let page: NoAccessPage
    /// What is wrong beside the access, or nothing when the bar of a window has it.
    let notices: [Notice]
    /// The box for the notices at the foot, or nil when the text is too large for anything but a
    /// list.
    let foot: CGRect?
    /// How large everything is.
    let sizes: AccessSizes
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
            raised
            ScrollView { raised }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .overlay {
            if let foot { FootNotices(notices: notices, box: foot, take: take) }
        }
    }

    /// The column with what stays free below it.
    ///
    /// The free part scrolls too. Otherwise the page would seem to end above its last words.
    private var raised: some View {
        column.padding(.bottom, width * sizes.free)
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 0) {
            EmptyWeek()
            AccessText(cause: page.cause, sizes: sizes)
                .padding(.horizontal, AccessDesign.left)
            if let tap = page.cause.button.tap {
                Button(page.cause.button.text) { take(tap) }
                    .buttonStyle(
                        FilledButtonStyle(
                            size: sizes.detail,
                            height: sizes.button,
                            air: sizes.air,
                        )
                    )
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
            if foot == nil, !notices.isEmpty {
                NoticeLines(notices: notices, take: take)
                    .padding(.horizontal, AccessDesign.left)
            }
        }
    }
}

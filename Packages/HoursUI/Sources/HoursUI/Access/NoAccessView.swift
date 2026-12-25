import HoursScreen
import SwiftUI

/// What stands on the screen without access to the calendars: an empty week, why nothing else is
/// there, and the button that leads to the figures.
struct NoAccessView: View {
    /// What the page says.
    let page: NoAccessPage
    /// Whether the text is too large for anything but a list.
    let isList: Bool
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
        .overlay(alignment: .bottom) {
            if !isList {
                // Where the buttons are on the other pages, which leave the same middle.
                NoticesView(notices: page.notices, take: take)
                    .frame(height: GlassDesign.button)
                    .padding(.bottom, GlassDesign.foot)
            }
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
                    .accessibilityIdentifier("access")
                    .padding(.horizontal, AccessDesign.left)
                    .padding(.top, AccessDesign.Button.head)
            }
            if isList, !page.notices.isEmpty {
                NoticeLines(notices: page.notices, take: take)
                    .padding(.horizontal, AccessDesign.left)
            }
        }
    }
}

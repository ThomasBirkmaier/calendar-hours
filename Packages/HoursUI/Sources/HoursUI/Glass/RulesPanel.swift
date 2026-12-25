import HoursScreen
import SwiftUI

/// The rules by which the app counts, on a panel of glass.
struct RulesPanel: View {
    private typealias Design = GlassDesign.Panel

    /// The rules.
    let page: RulesPage
    /// Hides the panel.
    let close: () -> Void
    @AccessibilityFocusState
    private var hasFocus: Bool
    @Environment(\.textScale)
    private var scale
    @Environment(\.isShown)
    private var isShown
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// How the texts come and go.
    ///
    /// They come once the glass is behind all of them, and go before it leaves them.
    private var change: Animation {
        if reducesMotion { return .crossing }
        return isShown
            ? .easeOut(duration: Design.comes).delay(Design.delay)
            : .linear(duration: Design.goes)
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            button
            ScrollView { button }
        }
        .opacity(isShown ? 1 : 0)
        .offset(y: isShown || reducesMotion ? 0 : Design.lower)
        .animation(change, value: isShown)
        .frame(maxWidth: Design.widest, alignment: .leading)
        .background { PanelGlass() }
        .opacity(isShown || !reducesMotion ? 1 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
        .accessibilityIdentifier("how it counts")
        .accessibilityFocused($hasFocus)
        .onAppear { hasFocus = true }
    }

    private var button: some View {
        Button(action: close) {
            lines.contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(page.lines) { line in
                HStack(spacing: Design.sign) {
                    RuleSign(sign: line.sign)
                    Text(verbatim: line.text)
                        .lettering(HomeDesign.Size.small, .regular, .ink)
                        .lineLimit(nil)
                        .lineSpacing(Design.leading * scale)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: Design.row)
            }
        }
        .padding(.vertical, Design.air)
        .padding(.leading, Design.left)
        .padding(.trailing, Design.right)
    }
}

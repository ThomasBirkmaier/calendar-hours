import HoursScreen
import SwiftUI

/// The rules by which the app counts, on a panel of glass.
struct RulesPanel: View {
    private typealias Design = GlassDesign.Panel

    /// The rules.
    let page: RulesPage
    /// Hides the panel.
    let close: () -> Void
    @State
    private var isThere = false
    @AccessibilityFocusState
    private var hasFocus: Bool
    @Environment(\.textScale)
    private var scale

    var body: some View {
        ViewThatFits(in: .vertical) {
            button
            ScrollView { button }
        }
        .opacity(isThere ? 1 : 0)
        .offset(y: isThere ? 0 : Design.lower)
        // The texts come once the glass is behind all of them.
        .animation(.easeOut(duration: Design.comes).delay(Design.delay), value: isThere)
        .frame(maxWidth: Design.widest, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: Design.corner, style: .circular))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
        .accessibilityIdentifier("how it counts")
        .accessibilityFocused($hasFocus)
        .onAppear {
            isThere = true
            hasFocus = true
        }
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

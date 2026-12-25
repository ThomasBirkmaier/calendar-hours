import HoursScreen
import SwiftUI

/// The rules by which the app counts, for a panel of glass.
struct RulesPanel: View {
    private typealias Design = GlassDesign.Panel

    /// The rules.
    let page: RulesPage
    /// Hides the panel.
    let close: () -> Void
    @AccessibilityFocusState
    private var hasFocus: Bool

    var body: some View {
        ViewThatFits(in: .vertical) {
            button
            ScrollView { button }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
        .accessibilityIdentifier("how it counts")
        .accessibilityFocused($hasFocus)
        .onAppear { hasFocus = true }
    }

    private var button: some View {
        Button(action: close) {
            RulesText(page: page).contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

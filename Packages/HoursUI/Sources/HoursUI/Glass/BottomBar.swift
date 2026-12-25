import HoursScreen
import SwiftUI

/// The buttons of glass at the foot of the screen, and the panel of rules above them.
struct BottomBar: View {
    /// What the buttons say and do.
    let figures: HomeFigures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion
    /// Whether VoiceOver is at the button of the rules.
    @AccessibilityFocusState
    private var isAtRules: Bool

    /// How the glass of the panel grows out of its button and goes back.
    private var change: Animation {
        typealias Panel = GlassDesign.Panel
        if reducesMotion { return .crossing }
        return figures.shownRules == nil
            ? .calm(Panel.closes) : .spring(duration: Panel.opens, bounce: Panel.swing)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if figures.shownRules != nil {
                // A tap anywhere closes the panel and does nothing else, whatever lies below it.
                Button(action: close) {
                    Color.clear.contentShape(.rect)
                }
                .buttonStyle(.plain)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: GlassDesign.Panel.foot) {
                if let rules = figures.shownRules {
                    // In one container with the buttons, its glass would lie above its own texts.
                    RulesPanel(page: rules, close: close)
                        .transition(PanelTransition())
                }
                GlassEffectContainer(spacing: 0) {
                    BottomButtons(figures: figures, isAtRules: $isAtRules, take: take)
                        .allowsHitTesting(figures.shownRules == nil)
                }
            }
            .padding(.bottom, GlassDesign.foot)
            .animation(change, value: figures.shownRules == nil)
        }
        .onChange(of: figures.shownRules == nil) { _, isClosed in
            if isClosed { isAtRules = true }
        }
    }

    private func close() {
        if figures.shownRules != nil { take(.step(.rules)) }
    }
}

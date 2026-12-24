import HoursScreen
import SwiftUI

/// The buttons of glass at the foot of the screen, and the panel of rules above them.
struct BottomBar: View {
    /// What the buttons say and do.
    let figures: HomeFigures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Namespace
    private var glass
    /// Whether VoiceOver is at the button of the rules.
    @AccessibilityFocusState
    private var isAtRules: Bool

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
            GlassEffectContainer(spacing: 0) {
                VStack(alignment: .leading, spacing: GlassDesign.Panel.foot) {
                    if let rules = figures.shownRules {
                        RulesPanel(page: rules, close: close)
                            .glassEffectID(GlassDesign.rules, in: glass)
                            .padding(.horizontal, GlassDesign.Panel.side)
                    }
                    BottomButtons(
                        figures: figures,
                        glass: glass,
                        isAtRules: $isAtRules,
                        take: take,
                    )
                    .allowsHitTesting(figures.shownRules == nil)
                }
            }
            .padding(.bottom, GlassDesign.foot)
        }
        .onChange(of: figures.shownRules == nil) { _, isClosed in
            if isClosed { isAtRules = true }
        }
    }

    private func close() {
        if figures.shownRules != nil { take(.step(.rules)) }
    }
}

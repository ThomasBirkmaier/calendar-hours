import HoursScreen
import SwiftUI

/// The three buttons at the foot of the screen, each of which has its place in a corner or in the
/// middle.
struct BottomButtons: View {
    /// What the buttons say and do.
    let figures: HomeFigures
    /// The room of names in which the button of the rules turns into their panel.
    let glass: Namespace.ID
    /// Tells whether VoiceOver is at the button of the rules, and leads it there.
    let isAtRules: AccessibilityFocusState<Bool>.Binding
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    /// Whether the settings are open, so that a word stands on their button.
    private var isInSettings: Bool {
        if case .settings = figures.opened { true } else { false }
    }

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                GlassButton(text: figures.rules, width: GlassDesign.button, take: take) {
                    InfoSign()
                }
                .glassEffectID(GlassDesign.rules, in: glass)
                .accessibilityFocused(isAtRules)
                .accessibilityIdentifier("rules")
                Spacer(minLength: 0)
                SettingsButton(text: figures.settings, isOpen: isInSettings, take: take)
                    .accessibilityIdentifier("settings")
            }
            if let today = figures.today {
                TodayButton(way: today, take: take)
                    .accessibilityIdentifier("today")
                    .transition(TodayTransition())
            }
        }
        .padding(.horizontal, GlassDesign.side)
        .animation(.easeInOut(duration: GlassDesign.fade), value: figures.today == nil)
    }
}

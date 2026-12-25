import HoursScreen
import SwiftUI

/// The three buttons at the foot of the screen, each of which has its place in a corner or in the
/// middle.
struct BottomButtons: View {
    /// What the buttons say and do.
    let figures: HomeFigures
    /// Tells whether VoiceOver is at the button of the rules, and leads it there.
    let isAtRules: AccessibilityFocusState<Bool>.Binding
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// Whether the settings are open, so that a word stands on their button.
    private var isInSettings: Bool {
        if case .settings = figures.opened { true } else { false }
    }

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                rules
                Spacer(minLength: 0)
                SettingsButton(text: figures.settings, isOpen: isInSettings, take: take)
                    .accessibilityIdentifier("settings")
                    .accessibilitySortPriority(VoiceOrder.settings)
            }
            if let today = figures.today {
                TodayButton(way: today, take: take)
                    .accessibilityIdentifier("today")
                    .accessibilitySortPriority(VoiceOrder.today)
                    .transition(TodayTransition(isStill: reducesMotion))
            }
        }
        .padding(.horizontal, GlassDesign.side)
        .animation(
            reducesMotion ? .crossing : .easeInOut(duration: GlassDesign.fade),
            value: figures.today == nil,
        )
    }

    /// The button of the rules, out of which their panel grows.
    private var rules: some View {
        GlassButton(text: figures.rules, width: GlassDesign.button, take: take) {
            InfoSign()
        }
        .accessibilityFocused(isAtRules)
        .accessibilityIdentifier("rules")
        .accessibilitySortPriority(VoiceOrder.rules)
    }
}

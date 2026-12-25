import HoursScreen
import SwiftUI

/// The ways back to today, to the rules and to the settings: buttons of glass at the foot of the
/// screen, unless a window has a bar for them.
struct HomeControls: View {
    /// What the buttons say and do.
    let figures: HomeFigures
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(WindowBar.self)
    private var bar: WindowBar?

    var body: some View {
        if let bar {
            Color.clear
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .onChange(of: figures, initial: true) { bar.figures = $1 }
                .onDisappear { bar.figures = nil }
        } else {
            BottomBar(figures: figures, take: take)
        }
    }
}

import HoursScreen
import SwiftUI

/// The line around a framed word, or the filling of one whose question is open.
struct WordFrame: View {
    /// How the word stands among the others.
    let look: FramedWordStyle.Look
    /// Whether a finger is on the word.
    let isPressed: Bool
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    var body: some View {
        let line = RoundedRectangle(cornerRadius: HairFrame.corner, style: .circular)
        let grid = PixelGrid(density: density)
        ZStack {
            line.fill(palette.color(of: .site)).opacity(look == .open ? 1 : 0)
            line.fill(palette.press).opacity(isPressed ? 1 : 0)
            line.strokeBorder(palette.color(of: .edge), lineWidth: grid.width(LineWidth.hair))
                .opacity(look == .closed || look == .quiet ? 1 : 0)
            line.strokeBorder(palette.color(of: .home), lineWidth: grid.width(LineWidth.plain))
                .opacity(look == .missing ? 1 : 0)
        }
        .animation(.easeInOut(duration: SettingsDesign.Sentence.fill), value: look)
    }
}

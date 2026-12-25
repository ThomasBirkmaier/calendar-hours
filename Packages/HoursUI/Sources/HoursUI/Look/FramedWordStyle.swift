import HoursScreen
import SwiftUI

/// A word with a line around it, which opens a question.
struct FramedWordStyle: ButtonStyle {
    /// How a word stands among the others.
    enum Look {
        /// A tap opens its question.
        case closed
        /// Its question is open.
        case open
        /// The question of another word is open, so this one steps back.
        case resting
        /// What it names is missing on the device.
        case missing
    }

    /// Between the word and its line below it.
    private static let foot = 4.0

    /// The size of the word, in points.
    let size: Double
    /// How the word stands among the others.
    let look: Look
    /// How much wider and higher than its line the box for a finger is, at each side.
    let reach: CGSize
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density

    private var color: Color {
        switch look {
        case .closed: palette.color(of: .ink)
        case .open: palette.color(of: .siteText)
        case .resting, .missing: palette.color(of: .soft)
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        let line = RoundedRectangle(cornerRadius: HairFrame.corner, style: .circular)
        let grid = PixelGrid(density: density)
        configuration.label
            .lettering(size, .semibold)
            .foregroundStyle(color)
            .padding(.horizontal, HairFrame.side)
            .padding(.top, HairFrame.head)
            .padding(.bottom, Self.foot)
            .background { line.fill(palette.press).opacity(configuration.isPressed ? 1 : 0) }
            .background { line.fill(palette.color(of: .site)).opacity(look == .open ? 1 : 0) }
            .overlay {
                line.strokeBorder(palette.color(of: .edge), lineWidth: grid.width(LineWidth.hair))
                    .opacity(look == .closed ? 1 : 0)
            }
            .overlay {
                line.strokeBorder(palette.color(of: .home), lineWidth: grid.width(LineWidth.plain))
                    .opacity(look == .missing ? 1 : 0)
            }
            .animation(.easeInOut(duration: SettingsDesign.Sentence.fill), value: look)
            // Only its look takes this time, not the way that it moves meanwhile.
            .geometryGroup()
            .padding(.horizontal, reach.width)
            .padding(.vertical, reach.height)
            .contentShape(.rect)
            .padding(.horizontal, -reach.width)
            .padding(.vertical, -reach.height)
    }
}

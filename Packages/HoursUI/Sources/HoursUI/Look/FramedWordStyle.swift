import HoursScreen
import SwiftUI

/// A word with a line around it, which opens a question.
struct FramedWordStyle: ButtonStyle {
    /// How a word stands among the others.
    enum Look {
        /// A tap opens its question.
        case closed
        /// The same, but it says that something is not used, and nobody has to answer.
        case quiet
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
    /// Whether its letters are as light as those of the words around it.
    let isLight: Bool
    /// Whether the sentence draws its frame, because it goes from one word to another.
    let isFrameApart: Bool
    /// How much wider and higher than its line the box for a finger is, at each side.
    let reach: CGSize
    @Environment(\.palette)
    private var palette

    private var color: Color {
        switch look {
        case .closed: palette.color(of: .ink)
        case .open: palette.color(of: .siteText)
        case .quiet, .resting, .missing: palette.color(of: .soft)
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .lettering(size, isLight ? .regular : .semibold)
            .foregroundStyle(color)
            .padding(.horizontal, HairFrame.side)
            .padding(.top, HairFrame.head)
            .padding(.bottom, Self.foot)
            .background {
                // Where the sentence draws the frame, only the finger is seen here.
                WordFrame(
                    look: isFrameApart ? .resting : look,
                    isPressed: configuration.isPressed,
                )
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

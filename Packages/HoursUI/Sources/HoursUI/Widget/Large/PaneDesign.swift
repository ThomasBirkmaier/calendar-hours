/// The greys, the light and the shadows of the glass of the large widget.
enum PaneDesign {
    /// How strong black or white is on a light and on a dark background.
    typealias Strength = (light: Double, dark: Double)

    /// The pane from its top to its foot.
    enum Pane {
        static let top: TonePalette.Grey = (0xFF, 0x32)
        static let foot: TonePalette.Grey = (0xF8, 0x22)
    }

    /// Its edge from the top down to where it ends.
    ///
    /// Only the shadow follows at the foot. A line above it would look like a second edge.
    enum Edge {
        static let top: TonePalette.Grey = (0xD4, 0x9E)
        static let middle: TonePalette.Grey = (0xD4, 0x3D)
        /// The part of the height at which it ends.
        static let end = 0.85
    }

    /// Its round shoulder, which has light at the top and shade at the foot.
    enum Shoulder {
        static let light: Strength = (1, 0.14)
        static let shade: Strength = (0.17, 0.26)
        static let radius = 5.0
        /// How far down the light lies, and how far up the shade does.
        static let lower = 4.0
    }

    /// The shadow where it stands on the widget.
    enum Contact {
        static let strength: Strength = (0.34, 0.8)
        static let radius = 3.0
        static let lower = 2.5
    }

    /// The shadow around it.
    enum Near {
        static let strength: Strength = (0.2, 0.6)
        static let radius = 7.0
        static let lower = 4.0
    }

    /// The long shadow that falls down from it.
    enum Far {
        static let strength: Strength = (0.11, 0.45)
        static let radius = 21.0
        static let lower = 13.0
    }

    /// How strong the pane is where the system gives the colour.
    enum Clear {
        /// At its top and at its foot, and between its round shoulders.
        static let top = 0.3
        static let upper = 0.17
        static let lower = 0.13
        static let foot = 0.04
        /// The part of the height that a shoulder has.
        static let shoulder = 0.05
        /// Its edge at the corner that faces the light and at the opposite one, and between them.
        static let bright = 0.9
        static let calm = 0.35
    }
}

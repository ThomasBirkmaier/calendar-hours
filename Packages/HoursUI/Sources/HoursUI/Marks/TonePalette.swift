import HoursScreen
import SwiftUI

/// Gives each tone a colour.
///
/// All parts of a colour go from 0 to 255.
struct TonePalette {
    /// How bright a grey is on a light and on a dark background.
    private typealias Grey = (light: Double, dark: Double)

    private static let white = 255.0

    private static let ink: Grey = (0x11, 0xF2)
    private static let soft: Grey = (0x62, 0x98)
    private static let line: Grey = (0xD2, 0x30)
    private static let edge: Grey = (0xA3, 0x62)
    private static let site: Grey = (0x2B, 0xDA)
    private static let siteText: Grey = (0xFF, 0x0B)
    private static let siteAway: Grey = (0x8A, 0x68)
    private static let home: Grey = (0x44, 0xB4)
    private static let homeAway: Grey = (0x76, 0x8C)
    private static let rail: Grey = (0x7C, 0x7A)
    private static let pane: Grey = (0xFF, 0x12)
    private static let greys = [
        Tone.ink: ink, .soft: soft, .line: line, .edge: edge, .site: site, .siteText: siteText,
        .siteAway: siteAway, .home: home, .homeAway: homeAway, .rail: rail, .pane: pane,
    ]
    /// The only colour that is no grey, on a light background.
    private static let now = (red: 0xE0, green: 0x10, blue: 0x1A)
    /// The same on a dark background.
    private static let nowInDark = (red: 0xFF, green: 0x45, blue: 0x3A)

    private let scheme: ColorScheme

    private var now: Color {
        let parts = scheme == .dark ? Self.nowInDark : Self.now
        return Color(
            red: Double(parts.red) / Self.white,
            green: Double(parts.green) / Self.white,
            blue: Double(parts.blue) / Self.white,
        )
    }

    /// Creates the palette for a light or a dark background.
    init(_ scheme: ColorScheme) {
        self.scheme = scheme
    }

    /// Returns the colour of a mark, which can lie on the way from one tone to another.
    func color(of mark: Mark) -> Color {
        let color = color(of: mark.tone)
        guard let blend = mark.blend else { return color }
        return color.mix(with: self.color(of: blend.tone), by: blend.part, in: .device)
    }

    /// Returns the colour of a tone.
    ///
    /// Of an open one, which has no colour, only counts how much it covers.
    func color(of tone: Tone) -> Color {
        guard let grey = Self.greys[tone] else { return tone == .now ? now : .black }
        return Color(white: (scheme == .dark ? grey.dark : grey.light) / Self.white)
    }
}

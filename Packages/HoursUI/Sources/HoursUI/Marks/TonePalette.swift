import HoursScreen
import SwiftUI

/// Gives each tone a colour.
///
/// All parts of a colour go from 0 to 255.
struct TonePalette: Equatable {
    /// How bright a grey is on a light and on a dark background.
    typealias Grey = (light: Double, dark: Double)

    /// The greys that are others for a person who asks for more contrast.
    private enum Stronger {
        static let soft: Grey = (0x3A, 0xCC)
        static let line: Grey = (0x8A, 0x75)
        static let edge: Grey = (0x6A, 0x96)
        static let day: Grey = (0x11, 0xF2)
        static let siteAway: Grey = (0x68, 0x8E)
        static let homeAway: Grey = (0x4A, 0xBD)
        static let rail: Grey = (0x55, 0xA8)
    }

    /// What lies on what a finger touches: black on a light and white on a dark background, each
    /// with its strength.
    private enum Press {
        static let light = 0.05
        static let dark = 0.08
    }

    /// The line inside the edge of a dot in the colour of a calendar: black on a light and white
    /// on a dark background, each with its strength.
    private enum Rim {
        static let usual = 0.35
        static let strongerLight = 0.6
        static let strongerDark = 0.5
    }

    /// How strong the tones are where the system gives the colour.
    private enum OnWallpaper {
        private static let soft = 0.85
        private static let rail = 0.55
        private static let line = 0.3
        private static let siteAway = 0.5
        private static let homeAway = 0.65
        /// The tones that do not have their full strength.
        static let strengths = [
            Tone.soft: soft, .rail: rail, .line: line, .siteAway: siteAway, .homeAway: homeAway,
        ]
    }

    /// The greys that are not white in a widget without hues, usually and with more contrast.
    ///
    /// The system makes everything that is dark weak there.
    private enum WithoutHue {
        private static let soft = (usual: 0xB3, stronger: 0xCC)
        private static let line = (usual: 0x55, stronger: 0x75)
        private static let home = (usual: 0x99, stronger: 0xF2)
        private static let rail = (usual: 0x99, stronger: 0xA8)
        static let greys = [Tone.soft: soft, .line: line, .home: home, .rail: rail]
    }

    private static let white = 255.0

    private static let ground: Grey = (0xF8, 0x07)
    private static let ink: Grey = (0x11, 0xF2)
    private static let soft: Grey = (0x62, 0x98)
    private static let line: Grey = (0xD2, 0x30)
    private static let edge: Grey = (0xA3, 0x62)
    private static let site: Grey = (0x2B, 0xDA)
    private static let siteText: Grey = (0xFF, 0x0B)
    private static let siteAway: Grey = (0x8A, 0x68)
    private static let awayText: Grey = (0x11, 0xF2)
    private static let home: Grey = (0x44, 0xB4)
    private static let homeAway: Grey = (0x76, 0x8C)
    private static let rail: Grey = (0x7C, 0x7A)
    private static let pane: Grey = (0xFF, 0x12)
    private static let card: Grey = (0xFF, 0x18)
    private static let switchOn: Grey = (0x2B, 0x8C)
    private static let greys = [
        Tone.ink: ink, .soft: soft, .line: line, .edge: edge, .site: site, .siteText: siteText,
        .siteAway: siteAway, .awayText: awayText, .home: home, .homeAway: homeAway, .rail: rail,
        .pane: pane,
    ]
    private static let strongerGreys = [
        Tone.ink: ink, .soft: Stronger.soft, .line: Stronger.line, .edge: Stronger.edge,
        .site: Stronger.day, .siteText: siteText, .siteAway: Stronger.siteAway,
        .awayText: siteText, .home: Stronger.day, .homeAway: Stronger.homeAway,
        .rail: Stronger.rail, .pane: pane,
    ]
    /// The only colour that is no grey, on a light background.
    private static let now = (red: 0xE0, green: 0x10, blue: 0x1A)
    /// The same on a dark background.
    private static let nowInDark = (red: 0xFF, green: 0x45, blue: 0x3A)

    private let scheme: ColorScheme
    private let contrast: ColorSchemeContrast
    /// Whether glass lies on the sheet.
    private var hasGlass = false
    /// Whether everything stands on the wallpaper, where the system gives the colour.
    private var isOnWallpaper = false
    /// Whether the system takes the background and all hues away.
    private var isWithoutHue = false

    /// Whether nothing but its strength tells a tone from another, so that a word has to be cut out
    /// of what is filled.
    var isOfOneColor: Bool { isOnWallpaper || isWithoutHue }
    /// Whether the person asks for more contrast.
    var hasMoreContrast: Bool { contrast == .increased }
    /// The background of everything.
    var ground: Color { color(of: Self.ground) }
    /// The background of a widget.
    var card: Color { color(of: Self.card) }
    /// The switch of the system when it is on.
    var switchOn: Color { color(of: Self.switchOn) }
    /// What a finger touches.
    var press: Color {
        scheme == .dark ? .white.opacity(Press.dark) : .black.opacity(Press.light)
    }

    /// The line inside the edge of a dot in the colour of a calendar.
    ///
    /// With it a white calendar is seen on a light background, and a black one on a dark one.
    var rim: Color {
        let isStronger = contrast == .increased
        return scheme == .dark
            ? .white.opacity(isStronger ? Rim.strongerDark : Rim.usual)
            : .black.opacity(isStronger ? Rim.strongerLight : Rim.usual)
    }
    /// How wide this line is, in points.
    var rimWidth: Double { contrast == .increased ? LineWidth.fine : LineWidth.hair }

    private var now: Color {
        let parts = scheme == .dark ? Self.nowInDark : Self.now
        return Color(
            red: Double(parts.red) / Self.white,
            green: Double(parts.green) / Self.white,
            blue: Double(parts.blue) / Self.white,
        )
    }

    /// Creates the palette for a light or a dark background and for the contrast that a person
    /// asks for.
    init(_ scheme: ColorScheme, _ contrast: ColorSchemeContrast) {
        self.scheme = scheme
        self.contrast = contrast
    }

    /// Returns the same colours for a sheet that has glass above it.
    ///
    /// In the dark, the glass of the system adds light of its own. So the sheet is black there.
    func belowGlass() -> Self {
        var palette = self
        palette.hasGlass = true
        return palette
    }

    /// Returns the tones for the Lock Screen and for a clear or tinted Home Screen: one colour of
    /// the system in several strengths.
    func onWallpaper() -> Self {
        var palette = self
        palette.isOnWallpaper = true
        return palette
    }

    /// Returns the tones for a widget of which the system takes the background and all hues away.
    ///
    /// It does so in the light appearance as in the dark one, for example on the desktop of a Mac
    /// behind windows.
    func withoutHue() -> Self {
        var palette = self
        palette.isWithoutHue = true
        return palette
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
        if isOnWallpaper { return .primary.opacity(OnWallpaper.strengths[tone] ?? 1) }
        if isWithoutHue {
            guard let grey = WithoutHue.greys[tone] else { return .white }
            return Color(
                white: Double(contrast == .increased ? grey.stronger : grey.usual) / Self.white
            )
        }
        if hasGlass, tone == .pane { return scheme == .dark ? .black : .white }
        let all = contrast == .increased ? Self.strongerGreys : Self.greys
        guard let grey = all[tone] else { return tone == .now ? now : .black }
        return color(of: grey)
    }

    /// Returns the one of both greys that belongs to the background.
    func color(of grey: Grey) -> Color {
        Color(white: (scheme == .dark ? grey.dark : grey.light) / Self.white)
    }
}

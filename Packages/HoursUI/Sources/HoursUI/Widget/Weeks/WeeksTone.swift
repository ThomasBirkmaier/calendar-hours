import HoursScreen
import SwiftUI

/// A grey of the widget of seven weeks, which tells there what words say in the other widgets.
struct WeeksTone {
    /// The greys on a light and on a dark background.
    private enum Greys {
        static let site: TonePalette.Grey = (0xA2, 0x63)
        static let home: TonePalette.Grey = (0xCF, 0x3A)
        static let homeOnGlass: TonePalette.Grey = (0xAB, 0x7C)
        static let day: TonePalette.Grey = (0x4A, 0xC6)
        static let dayAtHome: TonePalette.Grey = (0xBD, 0x5A)
        static let target: TonePalette.Grey = (0xAB, 0x5E)
    }

    /// How strong they are where the system gives the colour.
    private enum Strengths {
        static let site = 0.52
        static let home = 0.26
        static let homeOnGlass = 0.48
        static let day = 0.88
        static let dayAtHome = 0.38
        static let target = 0.45
    }

    /// The days on site and those at home in a column that is not read.
    static let site = Self(Greys.site, Strengths.site, stronger: .siteAway)
    static let home = Self(Greys.home, Strengths.home, stronger: .homeAway)
    /// The days at home in the column on the glass.
    static let homeOnGlass = Self(Greys.homeOnGlass, Strengths.homeOnGlass, stronger: .home)
    /// The same beside the large figure.
    static let day = Self(Greys.day, Strengths.day, stronger: .site)
    static let dayAtHome = Self(Greys.dayAtHome, Strengths.dayAtHome, stronger: .home)
    /// The line of the target hours.
    static let target = Self(Greys.target, Strengths.target, stronger: .rail)

    private let grey: TonePalette.Grey
    private let strength: Double
    private let stronger: Tone

    /// Creates a tone.
    ///
    /// - Parameters:
    ///   - grey: The grey on a light and on a dark background.
    ///   - strength: How strong it is where the system gives the colour.
    ///   - stronger: The tone that stands for it where a person asks for more contrast.
    private init(_ grey: TonePalette.Grey, _ strength: Double, stronger: Tone) {
        self.grey = grey
        self.strength = strength
        self.stronger = stronger
    }

    /// Returns its colour.
    func color(in palette: TonePalette) -> Color {
        if palette.hasMoreContrast { return palette.color(of: stronger) }
        return palette.isOfOneColor ? .primary.opacity(strength) : palette.color(of: grey)
    }
}

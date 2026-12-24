import HoursScreen
import SwiftUI

/// Gives each tone a colour.
struct TonePalette {
    /// How bright a tone is on a light and on a dark background, from 0 to 1.
    private typealias Brightness = (light: Double, dark: Double)

    private static let ink: Brightness = (0.1, 0.95)
    private static let soft: Brightness = (0.42, 0.64)
    private static let site: Brightness = (0.22, 0.86)
    private static let home: Brightness = (0.48, 0.58)
    private static let today: Brightness = (0, 1)

    private let scheme: ColorScheme

    /// Creates the palette for a light or a dark background.
    init(_ scheme: ColorScheme) {
        self.scheme = scheme
    }

    /// Returns the colour of a tone.
    func color(of tone: Tone) -> Color {
        let brightness =
            switch tone {
            case .ink: Self.ink
            case .soft: Self.soft
            case .site: Self.site
            case .home: Self.home
            case .today: Self.today
            }
        return Color(white: scheme == .dark ? brightness.dark : brightness.light)
    }
}

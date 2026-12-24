import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@Suite("The colours")
struct TonePaletteTests {
    /// What the guidelines for accessible content ask of a text and of anything else that means
    /// something.
    private static let least = [Tone.ink: 4.5, .soft: 4.5, .today: 3, .site: 3, .home: 3]

    /// Returns how much light a colour gives, from 0 to 1.
    private static func light(of color: Color) -> Double {
        let parts = color.resolve(in: EnvironmentValues())
        return 0.213 * Double(parts.linearRed) + 0.715 * Double(parts.linearGreen)
            + 0.072 * Double(parts.linearBlue)
    }

    @Test(arguments: [ColorScheme.light, .dark], Tone.allCases)
    func `every colour stands out from the background`(scheme: ColorScheme, tone: Tone) throws {
        let light = Self.light(of: TonePalette(scheme).color(of: tone))
        let background = scheme == .dark ? 0.0 : 1
        let contrast = (max(light, background) + 0.05) / (min(light, background) + 0.05)
        #expect(contrast >= (try #require(Self.least[tone])))
    }
}

import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("The colours")
struct TonePaletteTests {
    /// What the guidelines for accessible content ask of a text and of all that has a meaning.
    ///
    /// The fine lines only divide, and nothing is written with the sheet below the glass.
    private static let least = [
        (Tone.ink, 4.5), (.soft, 4.5), (.now, 4.5), (.site, 3), (.siteAway, 3), (.home, 3),
        (.homeAway, 3),
    ]

    /// Returns how much light a colour gives, from 0 to 1.
    private static func light(of color: Color) -> Double {
        let parts = color.resolve(in: EnvironmentValues())
        return 0.213 * Double(parts.linearRed) + 0.715 * Double(parts.linearGreen)
            + 0.072 * Double(parts.linearBlue)
    }

    @Test(arguments: [ColorScheme.light, .dark], least)
    func `every colour stands out from the background`(scheme: ColorScheme, least: (Tone, Double)) {
        let light = Self.light(of: TonePalette(scheme).color(of: least.0))
        let background = scheme == .dark ? 0.0 : 1
        let contrast = (max(light, background) + 0.05) / (min(light, background) + 0.05)
        #expect(contrast >= least.1)
    }

    @Test
    func `a mark on its way to another tone has a colour between both`() {
        let palette = TonePalette(.light)
        let dot = Mark.Form.dot(
            Mark.Dot(middle: Spot(left: 0, top: 0), radius: 1, outline: nil)
        )
        let color = palette.color(of: Mark(dot, .site).turned(to: .soft, 0.5))
        let red = Double(color.resolve(in: EnvironmentValues()).red) * 255
        #expect(abs(red - Double(0x2B + 0x62) / 2) < 1)
    }
}

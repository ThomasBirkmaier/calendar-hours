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
    /// What the colours for more contrast reach instead.
    ///
    /// The red of now stays, because a darker one would look like a grey.
    private static let more = [
        (Tone.ink, 5.0), (.soft, 5), (.now, 4.5), (.site, 5), (.siteAway, 5), (.home, 5),
        (.homeAway, 5),
    ]

    /// Returns how much light a colour gives, from 0 to 1.
    private static func light(of color: Color) -> Double {
        let parts = color.resolve(in: EnvironmentValues())
        return 0.213 * Double(parts.linearRed) + 0.715 * Double(parts.linearGreen)
            + 0.072 * Double(parts.linearBlue)
    }

    /// Returns how much a colour stands out from the background, from 1 to 21.
    private static func contrast(of color: Color, on palette: TonePalette) -> Double {
        contrast(light(of: color), light(of: palette.ground))
    }

    private static func contrast(_ one: Double, _ other: Double) -> Double {
        (max(one, other) + 0.05) / (min(one, other) + 0.05)
    }

    @Test(arguments: [ColorScheme.light, .dark], least)
    func `[SR-1bb546215ea8/AK-mhtn] [SR-1bb546215ea8/AK-dtr5] every colour stands out`(
        scheme: ColorScheme,
        least: (Tone, Double),
    ) {
        let palette = TonePalette(scheme, .standard)
        #expect(Self.contrast(of: palette.color(of: least.0), on: palette) >= least.1)
        #expect((Self.light(of: palette.ground) > 0.5) == (scheme == .light))
    }

    @Test(arguments: [ColorScheme.light, .dark], more)
    func `[SR-93e4440dbf03/AK-n9zv] every colour stands out further with more contrast`(
        scheme: ColorScheme,
        more: (Tone, Double),
    ) {
        let palette = TonePalette(scheme, .increased)
        #expect(Self.contrast(of: palette.color(of: more.0), on: palette) >= more.1)
    }

    @Test(arguments: [ColorScheme.light, .dark], [ColorSchemeContrast.standard, .increased])
    func `a date stands out from the day on which it lies`(
        scheme: ColorScheme,
        contrast: ColorSchemeContrast,
    ) {
        let palette = TonePalette(scheme, contrast)
        for (text, day) in [(Tone.siteText, Tone.site), (.awayText, .siteAway)] {
            let lights = [text, day].map { Self.light(of: palette.color(of: $0)) }
            #expect(Self.contrast(lights[0], lights[1]) >= 4.5)
        }
    }

    @Test
    func `the rim of a dot is stronger and no hairline for a person who asks for more contrast`() {
        let (light, dark) = (TonePalette(.light, .standard), TonePalette(.dark, .standard))
        #expect(light.rim == .black.opacity(0.35) && dark.rim == .white.opacity(0.35))
        #expect(light.rimWidth == LineWidth.hair && dark.rimWidth == LineWidth.hair)
        let stronger = [ColorScheme.light, .dark].map { TonePalette($0, .increased) }
        #expect(stronger.map(\.rim) == [.black.opacity(0.6), .white.opacity(0.5)])
        #expect(stronger.allSatisfy { $0.rimWidth == LineWidth.fine })
    }

    @Test(arguments: Tone.allCases, [ColorSchemeContrast.standard, .increased])
    func `every tone but the open one has a colour`(tone: Tone, contrast: ColorSchemeContrast) {
        let colors = [ColorScheme.light, .dark].map { TonePalette($0, contrast).color(of: tone) }
        #expect(colors.allSatisfy { $0 != .black } == (tone != .open))
    }

    @Test(arguments: [(ColorScheme.light, 0xFF, 0xFF), (.dark, 0x12, 0x00)])
    func `the sheet is darker below glass, which adds light in the dark`(
        scheme: ColorScheme,
        plain: Int,
        glass: Int,
    ) {
        let palette = TonePalette(scheme, .standard)
        let seen = [palette, palette.belowGlass()]
            .map { palette in
                let color = palette.color(of: .pane).resolve(in: EnvironmentValues())
                return Int((Double(color.red) * 255).rounded())
            }
        #expect(seen == [plain, glass])
        #expect(palette.belowGlass().color(of: .ink) == palette.color(of: .ink))
    }

    @Test
    func `on a wallpaper the soft texts and the rest of a bar are weaker than what counts`() {
        let palette = TonePalette(.dark, .standard).onWallpaper()
        let strengths = [Tone.ink, .site, .soft, .rail]
            .map { palette.color(of: $0).resolve(in: EnvironmentValues()).opacity }
        #expect(strengths[0] == strengths[1])
        #expect(strengths[1] > strengths[2] && strengths[2] > strengths[3])
    }

    @Test(arguments: [
        (ColorSchemeContrast.standard, [0xFF, 0xFF, 0xFF, 0xB3, 0x99, 0x99, 0x55]),
        (.increased, [0xFF, 0xFF, 0xFF, 0xCC, 0xF2, 0xA8, 0x75]),
    ])
    func `without hues every tone is a light grey in every appearance`(
        contrast: ColorSchemeContrast,
        greys: [Int],
    ) {
        for scheme in [ColorScheme.light, .dark] {
            let palette = TonePalette(scheme, contrast).withoutHue()
            let tones = [Tone.ink, .site, .now, .soft, .home, .rail, .line]
            let seen = tones.map { tone in
                let color = palette.color(of: tone).resolve(in: EnvironmentValues())
                return Int((Double(color.green) * 255).rounded())
            }
            #expect(seen == greys)
            #expect(palette.color(of: .now) == palette.color(of: .ink))
        }
    }

    @Test
    func `a mark on its way to another tone has a colour between both`() {
        let palette = TonePalette(.light, .standard)
        let dot = Mark.Form.dot(
            Mark.Dot(middle: Spot(left: 0, top: 0), radius: 1, outline: nil)
        )
        let color = palette.color(of: Mark(dot, .site).turned(to: .soft, 0.5))
        let red = Double(color.resolve(in: EnvironmentValues()).red) * 255
        #expect(abs(red - Double(0x2B + 0x62) / 2) < 1)
    }
}

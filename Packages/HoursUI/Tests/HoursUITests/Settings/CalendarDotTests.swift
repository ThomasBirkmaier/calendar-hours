import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The dot of a calendar")
struct CalendarDotTests {
    private static let side = 60
    private static let known = CalendarID("known")
    private static let missing = CalendarDescription(title: "Days off", account: "Cloud")

    /// Draws a dot on the background of the settings, so much larger than usual.
    private static func drawing(
        of calendar: CalendarChoice.Identity,
        in color: CGColor = .black,
        _ palette: TonePalette = TonePalette(.light, .standard),
        grown scale: Double = 1,
    ) -> Drawing {
        let dot = CalendarDot(calendar: calendar)
            .environment(\.calendarColors, [known: color])
            .environment(\.palette, palette)
            .environment(\.signScale, scale)
        return Drawing(of: dot, on: palette.ground, width: side, height: side)
    }

    /// Returns the points that differ from the background, from the first to the last on each side.
    private static func box(of drawing: Drawing) throws -> CGRect {
        let ground = Int(drawing.brightness(0, 0))
        let places = (0..<side * side).map { ($0 % side, $0 / side) }
            .filter { abs(Int(drawing.brightness($0, $1)) - ground) > 12 }
        let (lefts, tops) = (places.map(\.0), places.map(\.1))
        let (left, top) = (try #require(lefts.min()), try #require(tops.min()))
        let (right, foot) = (try #require(lefts.max()), try #require(tops.max()))
        return CGRect(x: left, y: top, width: right + 1 - left, height: foot + 1 - top)
    }

    @Test(arguments: [ColorSchemeContrast.standard, .increased])
    func `a white calendar is seen in the light and a nearly black one in the dark`(
        contrast: ColorSchemeContrast
    ) throws {
        for (scheme, white) in [(ColorScheme.light, 1.0), (.dark, 0.05)] {
            let palette = TonePalette(scheme, contrast)
            let color = CGColor(srgbRed: white, green: white, blue: white, alpha: 1)
            let drawing = Self.drawing(of: .device(Self.known), in: color, palette)
            let usual = CGColor(srgbRed: 0.5, green: 0.5, blue: 0.5, alpha: 1)
            let size = try Self.box(of: Self.drawing(of: .device(Self.known), in: usual, palette))
            #expect(try Self.box(of: drawing) == size)
        }
    }

    @Test
    func `its rim lies over the colour and does not grow with the text`() throws {
        let white = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        let drawing = Self.drawing(of: .device(Self.known), in: white, grown: 5)
        let box = try Self.box(of: drawing)
        #expect(abs(box.width - 5 * ChoiceDesign.Dot.size) <= 1)
        let middle = CGRect(x: box.minX, y: box.midY, width: box.width, height: 1)
        let points = drawing.contents(of: middle)
        #expect(points.dropFirst(2).dropLast(2).allSatisfy { $0 == 255 })
        #expect(points.prefix(2).contains { $0 < 200 } && points.suffix(2).contains { $0 < 200 })
    }

    @Test(arguments: zip([2.0, 3], [[1.0, 1], [1, 2]]))
    func `its rim has whole pixels, and more of them with high contrast where these are small`(
        density: Double,
        widths: [Double],
    ) {
        let white = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        let seen = [(ColorSchemeContrast.standard, 0.35), (.increased, 0.6)]
            .map { contrast, strength in
                let dot = CalendarDot(calendar: .device(Self.known))
                    .environment(\.calendarColors, [Self.known: white])
                    .environment(\.palette, TonePalette(.light, contrast))
                    .environment(\.displayScale, density)
                    .frame(width: 20, height: 20)
                    .scaleEffect(density, anchor: .topLeading)
                let drawing = Drawing(of: dot, on: .white, width: Self.side, height: Self.side)
                // The row through the middle up to the middle of the dot crosses the rim once.
                let half = CGRect(x: 0, y: 10 * density, width: 5 * density, height: 1)
                return drawing.contents(of: half).reduce(0) { $0 + Double(255 - $1) }
                    / 255 / strength
            }
        #expect(zip(seen, widths).allSatisfy { abs($0 - $1) < 0.2 })
    }

    @Test
    func `the ring of a missing calendar has no rim`() {
        let palette = TonePalette(.light, .standard)
        let ring = Circle()
            .strokeBorder(palette.color(of: .home), lineWidth: 1)
            .frame(width: ChoiceDesign.Dot.size, height: ChoiceDesign.Dot.size)
            .padding(.leading, ChoiceDesign.Dot.left)
            .padding(.trailing, ChoiceDesign.Dot.right)
        let all = CGRect(x: 0, y: 0, width: Self.side, height: Self.side)
        let alone = Drawing(of: ring, on: palette.ground, width: Self.side, height: Self.side)
        let drawing = Self.drawing(of: .missing(Self.missing), palette)
        #expect(drawing.contents(of: all) == alone.contents(of: all))
    }

    @Test
    func `a calendar whose colour is not known yet has its room and no ring`() {
        let unknown = CalendarChoice.Identity.device(CalendarID("unknown"))
        let drawing = Self.drawing(of: unknown)
        let all = CGRect(x: 0, y: 0, width: Self.side, height: Self.side)
        #expect(Set(drawing.contents(of: all)).count == 1)
        let ring = CalendarDot(calendar: .missing(Self.missing))
        #expect(Drawing.width(of: CalendarDot(calendar: unknown)) == Drawing.width(of: ring))
    }
}

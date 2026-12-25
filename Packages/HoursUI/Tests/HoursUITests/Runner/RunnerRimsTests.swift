import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The shades inside of the runner")
struct RunnerRimsTests {
    private static let rest = Box(left: 25, top: 20, width: 50, height: 50)
    private static let grown = Box(left: 22, top: 13, width: 56, height: 64)

    /// Draws the shades in a box, by default as if no finger held it.
    private func draw(
        _ box: Box,
        rim: Double = 8,
        growth: Double = 0,
        on scheme: ColorScheme = .light,
    ) -> Drawing {
        let rims = RunnerRims(box: box, radius: 8, rim: rim, growth: growth, meter: nil)
        let ground = scheme == .dark ? Color.black : .white
        return Drawing(of: rims.environment(\.colorScheme, scheme), on: ground)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func `the rims are strongest at the edge and end after their width`(scheme: ColorScheme) {
        let drawing = draw(Self.rest, on: scheme)
        let ground = Int(drawing.brightness(50, 45))
        for (edge, inwards) in [(25, 1), (74, -1)] {
            let shade = (0..<10)
                .map { abs(Int(drawing.brightness(edge + $0 * inwards, 45)) - ground) }
            #expect(18...24 ~= shade[0])
            #expect(zip(shade, shade.dropFirst()).prefix(7).allSatisfy { $0 > $1 })
            #expect(shade[8] == 0 && shade[9] == 0)
        }
        // Above and below there is no rim.
        #expect(abs(Int(drawing.brightness(50, 20)) - ground) == 0)
    }

    @Test
    func `the rims stay within the round corners`() {
        let drawing = draw(Self.rest)
        #expect(drawing.brightness(25, 20) == 255 && drawing.brightness(74, 69) == 255)
        #expect(drawing.brightness(25, 45) < 240 && drawing.brightness(24, 45) == 255)
    }

    @Test
    func `a shade comes at all edges as far as the glass has grown under a finger`() {
        let drawings = [0, 0.5, 1].map { draw(Self.grown, growth: $0) }
        for (left, top) in [(23, 45), (50, 14)] {
            let light = drawings.map { Int($0.brightness(left, top)) }
            #expect(light[0] > light[1] && light[1] > light[2] && light[0] - light[2] > 5)
        }
        #expect(drawings[2].brightness(50, 45) >= 254)
    }

    @Test
    func `this shade is the same on both sides at the edge of the screen`() {
        let box = Box(left: 2, top: 13, width: 56, height: 64)
        let drawing = draw(box, rim: 0, growth: 1)
        let (left, right) = (Int(drawing.brightness(3, 45)), Int(drawing.brightness(56, 45)))
        #expect(left < 250 && abs(left - right) <= 1)
    }
}

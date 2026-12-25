import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The light around the runner")
struct RunnerShadeTests {
    private static let rest = Box(left: 25, top: 20, width: 50, height: 50)
    private static let grown = Box(left: 22, top: 13, width: 56, height: 64)

    /// Draws the light around a box, by default as if no finger held it.
    private func draw(
        _ box: Box,
        growth: Double = 0,
        hasShadows: Bool = true,
        on scheme: ColorScheme = .light,
        _ ground: Color = .white,
    ) -> Drawing {
        let shade = RunnerShade(
            box: box,
            radius: 8,
            growth: growth,
            hasShadows: hasShadows,
            meter: nil,
        )
        return Drawing(of: shade.environment(\.colorScheme, scheme), on: ground)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func `the shadow lies below the glass and not on its sheet`(scheme: ColorScheme) {
        let drawing = draw(Self.rest, growth: 1, on: scheme)
        #expect(drawing.brightness(50, 75) < 250)
        #expect(drawing.brightness(50, 75) < drawing.brightness(50, 90))
        #expect(drawing.brightness(50, 75) < drawing.brightness(50, 15))
        #expect((25..<75).allSatisfy { drawing.brightness($0, 45) == 255 })
    }

    @Test
    func `the contour lies just outside of the glass`() {
        let drawing = draw(Self.rest)
        #expect(drawing.brightness(50, 19) < drawing.brightness(50, 17))
        #expect(drawing.brightness(50, 19) < 215 && drawing.brightness(50, 20) == 255)
    }

    @Test
    func `in the dark the contour is brighter than the ground, and so is the close shadow`() {
        let drawing = draw(Self.rest, on: .dark, .black)
        #expect(drawing.brightness(50, 15) == 0 && drawing.brightness(50, 45) == 0)
        #expect(drawing.brightness(50, 19) >= 25)
        #expect(drawing.brightness(50, 71) >= 4 && drawing.brightness(50, 71) < 20)
    }

    @Test
    func `the close shadow makes the ground right below the glass darker`() {
        // Beside its middle, where the wide shadow is weak.
        #expect(draw(Self.rest).brightness(36, 71) < 244)
    }

    @Test
    func `glass that has grown under a finger has more shadow`() {
        let light = [0, 0.5, 1].map { Int(draw(Self.grown, growth: $0).brightness(50, 95)) }
        #expect(light[0] > light[1] && light[1] > light[2] && light[0] - light[2] >= 4)
    }

    @Test
    func `without shadows only the contour is left, also while a finger holds the glass`() {
        let drawing = draw(Self.grown, growth: 1, hasShadows: false)
        #expect(drawing.brightness(50, 12) < 215)
        #expect([5, 14, 45, 75, 79, 95].allSatisfy { drawing.brightness(50, $0) == 255 })
    }

    @Test
    func `a very narrow runner still has a contour`() {
        let drawing = draw(Box(left: 48, top: 20, width: 4, height: 50))
        #expect(drawing.brightness(47, 45) < 230 && drawing.brightness(50, 45) == 255)
    }
}

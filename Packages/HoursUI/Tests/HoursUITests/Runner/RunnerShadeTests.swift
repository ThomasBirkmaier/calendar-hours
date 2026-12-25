import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The light around the runner")
struct RunnerShadeTests {
    private static let rest = Box(left: 25, top: 20, width: 50, height: 50)
    private static let grown = Box(left: 22, top: 13, width: 56, height: 64)

    /// Draws the light around a box, as if the glass had grown there from another box.
    private func draw(
        _ box: Box,
        from rest: Box? = nil,
        on scheme: ColorScheme = .light,
        _ ground: Color = .white,
    ) -> Drawing {
        let shade = RunnerShade(box: box, rest: rest ?? box, radius: 8, meter: nil)
        return Drawing(of: shade.environment(\.colorScheme, scheme), on: ground)
    }

    @Test(arguments: [ColorScheme.light, .dark])
    func `the shadow lies below the glass and not on its sheet`(scheme: ColorScheme) {
        let drawing = draw(Self.rest, on: scheme)
        #expect(drawing.brightness(50, 75) < 250)
        #expect(drawing.brightness(50, 75) < drawing.brightness(50, 90))
        #expect(drawing.brightness(50, 75) < drawing.brightness(50, 15))
        #expect((27..<73).allSatisfy { drawing.brightness($0, 45) == 255 })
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
    func `glass that has grown under a finger has more shadow and a shade inside`() {
        let still = draw(Self.grown)
        let held = draw(Self.grown, from: Self.rest)
        #expect(Int(still.brightness(50, 95)) - Int(held.brightness(50, 95)) >= 4)
        #expect(still.brightness(23, 45) == 255 && held.brightness(23, 45) < 250)
        #expect(held.brightness(50, 45) >= 254)
    }

    @Test
    func `this light comes as far as the glass has grown`() {
        let halfway = Box(left: 23.5, top: 16.5, width: 53, height: 57)
        let light = [Self.grown, halfway, Self.rest]
            .map { draw(Self.grown, from: $0).brightness(23, 45) }
        #expect(light[0] > light[1] && light[1] > light[2])
        #expect(RunnerDesign.Lifted.growth == Design.Runner.swell.end)
    }

    @Test
    func `the shade inside is the same on both sides at the edge of the screen`() {
        let box = Box(left: 2, top: 13, width: 56, height: 64)
        let drawing = draw(box, from: Box(left: 5, top: 20, width: 50, height: 50))
        let (left, right) = (Int(drawing.brightness(3, 45)), Int(drawing.brightness(56, 45)))
        #expect(left < 250 && abs(left - right) <= 1)
    }

    @Test
    func `a very narrow runner still has a contour`() {
        let drawing = draw(Box(left: 48, top: 20, width: 4, height: 50))
        #expect(drawing.brightness(47, 45) < 230 && drawing.brightness(50, 45) == 255)
    }
}

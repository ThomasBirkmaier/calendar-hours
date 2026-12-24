import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The light around the runner")
struct RunnerShadeTests {
    private static let rest = Box(left: 25, top: 20, width: 50, height: 50)
    private static let grown = Box(left: 22, top: 13, width: 56, height: 64)

    private func draw(_ box: Box, on scheme: ColorScheme) -> Drawing {
        let shade = RunnerShade(box: box, rest: Self.rest, radius: 8)
        return Drawing(of: shade.environment(\.colorScheme, scheme), on: .white)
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
        let drawing = draw(Self.rest, on: .light)
        #expect(drawing.brightness(50, 19) < drawing.brightness(50, 17))
        #expect(drawing.brightness(50, 19) < 215 && drawing.brightness(50, 20) == 255)
    }

    @Test
    func `glass that has grown under a finger has more shadow and a shade inside`() {
        let still = draw(Self.rest, on: .light)
        let held = draw(Self.grown, on: .light)
        #expect(held.brightness(50, 95) < still.brightness(50, 95))
        #expect(held.brightness(23, 45) < 255 && held.brightness(50, 45) >= 254)
    }

    @Test
    func `a very narrow runner still has a contour`() {
        let narrow = Box(left: 48, top: 20, width: 4, height: 50)
        let drawing = draw(narrow, on: .light)
        #expect(drawing.brightness(47, 45) < 230 && drawing.brightness(50, 45) == 255)
    }
}

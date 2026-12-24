import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The runner with glass and without")
struct RunnerPaneTests {
    @Test(arguments: [
        (false, ColorSchemeContrast.standard, true), (true, .standard, false),
        (false, .increased, false), (true, .increased, false),
    ])
    func `each of the two settings takes the glass away`(
        isOpaque: Bool,
        contrast: ColorSchemeContrast,
        isGlass: Bool,
    ) {
        #expect(RunnerView.isGlass(isOpaque: isOpaque, contrast: contrast) == isGlass)
    }

    @Test(arguments: [true, false])
    func `the ground covers the weeks`(isGlass: Bool) {
        let pane = Drawing(of: RunnerPane(runner: .wide, isGlass: isGlass), on: .black)
        #expect(pane.brightness(50, 50) == 255 && pane.brightness(22, 50) == 255)
        #expect(pane.brightness(10, 50) == 0 && pane.brightness(50, 97) == 0)
    }

    @Test
    func `only glass casts a shadow`() {
        let glass = Drawing(of: RunnerPane(runner: .wide, isGlass: true), on: .white)
        let plain = Drawing(of: RunnerPane(runner: .wide, isGlass: false), on: .white)
        #expect(glass.brightness(50, 93) < 250 && plain.brightness(50, 93) == 255)
        #expect(glass.brightness(50, 50) == 255)
    }

    @Test
    func `the border lies within the runner`() {
        let border = Drawing(of: RunnerBorder(runner: .wide), on: .white)
        #expect(border.brightness(20, 50) < 250 && border.brightness(79, 50) < 250)
        #expect(border.brightness(50, 10) < 250 && border.brightness(50, 89) < 250)
        #expect(border.brightness(19, 50) == 255 && border.brightness(80, 50) == 255)
        #expect(border.brightness(50, 50) == 255)
    }
}

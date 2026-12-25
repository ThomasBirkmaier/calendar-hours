import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The runner with glass and without")
struct RunnerViewTests {
    /// Draws an empty runner.
    private static func drawing(isGlass: Bool, isInFront: Bool = true) -> Drawing {
        let box = Box(left: 25, top: 20, width: 50, height: 50)
        let runner = Runner(
            box: box,
            rest: box,
            radius: 8,
            growth: 1,
            marks: [],
            labels: [],
            months: [],
            cursor: [],
        )
        let view = RunnerView(
            runner: runner,
            palette: TonePalette(.light, .standard),
            isGlass: isGlass,
            meter: nil,
        )
        return Drawing(of: view.environment(\.isInFront, isInFront), on: .white)
    }

    @Test(arguments: [
        (false, ColorSchemeContrast.standard, true), (true, .standard, false),
        (false, .increased, false), (true, .increased, false),
    ])
    func `each of the two settings takes the glass away`(
        reducesTransparency: Bool,
        contrast: ColorSchemeContrast,
        isGlass: Bool,
    ) {
        let seen = RunnerView.isGlass(
            reducesTransparency: reducesTransparency,
            contrast: contrast,
        )
        #expect(seen == isGlass)
    }

    @Test
    func `in a window behind others the glass has its contour and no shadow`() {
        let front = Self.drawing(isGlass: true)
        let behind = Self.drawing(isGlass: true, isInFront: false)
        #expect(front.brightness(50, 75) < 250 && behind.brightness(50, 75) == 255)
        #expect(behind.brightness(50, 19) < 215)
    }

    @Test
    func `without glass there is a border, but nothing around it`() {
        let drawing = Self.drawing(isGlass: false)
        #expect(drawing.isPainted(25, 45) && drawing.isPainted(50, 69))
        #expect([19, 70, 71, 75, 80].allSatisfy { drawing.brightness(50, $0) == 255 })
        #expect([20, 24, 75, 80].allSatisfy { drawing.brightness($0, 45) == 255 })
    }
}

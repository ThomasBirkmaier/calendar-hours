import AppKit
import SwiftUI
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The runner with glass and without")
struct RunnerViewTests {
    /// Returns an empty runner.
    private static func view(isGlass: Bool, isInFront: Bool) -> some View {
        let box = Box(left: 25, top: 20, width: 50, height: 50)
        let runner = Runner(
            box: box,
            rest: box,
            radius: 8,
            rim: 8,
            growth: 1,
            marks: [],
            labels: [],
            months: [],
            cursor: [],
        )
        return RunnerView(
            runner: runner,
            palette: TonePalette(.light, .standard),
            isGlass: isGlass,
            meter: nil,
        )
        .environment(\.isInFront, isInFront)
    }

    private static func drawing(isGlass: Bool, isInFront: Bool = true) -> Drawing {
        Drawing(of: view(isGlass: isGlass, isInFront: isInFront), on: .white)
    }

    /// Returns the layers of a window that shows an empty runner, as they lie one above the other.
    private static func layers(isGlass: Bool, isInFront: Bool) -> [CALayer] {
        let host = NSHostingView(rootView: view(isGlass: isGlass, isInFront: isInFront))
        host.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        host.layoutSubtreeIfNeeded()
        var (layers, open) = ([CALayer](), [host.layer].compactMap(\.self))
        while let layer = open.popLast() {
            layers.append(layer)
            open += (layer.sublayers ?? []).reversed()
        }
        return layers
    }

    /// Returns whether a layer is glass of the system, which has one for what lies behind it.
    private static func isGlass(_ layer: CALayer) -> Bool {
        "\(type(of: layer))" == "CABackdropLayer"
    }

    /// Returns whether a window that shows an empty runner has glass of the system.
    private static func hasGlass(isGlass: Bool, isInFront: Bool) -> Bool {
        layers(isGlass: isGlass, isInFront: isInFront).contains(where: Self.isGlass)
    }

    @Test(arguments: [
        (false, ColorSchemeContrast.standard, true), (true, .standard, false),
        (false, .increased, false), (true, .increased, false),
    ])
    func `[SR-0ba02f13900d/AK-csfw] [SR-0ba02f13900d/AK-mhr3] [SR-0ba02f13900d/AK-sy17] the glass`(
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
    func `the glass has rims, but not in a window behind others`() {
        let front = Self.drawing(isGlass: true)
        let behind = Self.drawing(isGlass: true, isInFront: false)
        #expect(front.brightness(26, 45) < 240 && behind.brightness(26, 45) == 255)
    }

    @Test
    func `the glass of the system is there only when it is wanted and in front`() {
        #expect(Self.hasGlass(isGlass: true, isInFront: true))
        #expect(!Self.hasGlass(isGlass: true, isInFront: false))
        #expect(!Self.hasGlass(isGlass: false, isInFront: true))
    }

    @Test
    func `the rims lie above the glass of the system, which would hide them`() throws {
        let layers = Self.layers(isGlass: true, isInFront: true)
        let glass = try #require(layers.lastIndex(where: Self.isGlass))
        // The runner is empty, so nothing else is drawn there.
        let above = layers[glass...].filter { "\(type(of: $0))" == "RBDrawingLayer" }
        #expect(above.count == 1)
    }

    @Test
    func `without glass there is a border, but nothing around it`() {
        let drawing = Self.drawing(isGlass: false)
        #expect(drawing.isPainted(25, 45) && drawing.isPainted(50, 69))
        #expect([19, 70, 71, 75, 80].allSatisfy { drawing.brightness(50, $0) == 255 })
        #expect([20, 24, 75, 80].allSatisfy { drawing.brightness($0, 45) == 255 })
    }
}

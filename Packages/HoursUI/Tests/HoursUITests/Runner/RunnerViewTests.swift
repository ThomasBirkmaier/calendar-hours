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

    /// Returns whether a window that shows an empty runner has glass of the system.
    ///
    /// This glass has a layer for what lies behind it.
    private static func hasGlass(isGlass: Bool, isInFront: Bool) -> Bool {
        let host = NSHostingView(rootView: view(isGlass: isGlass, isInFront: isInFront))
        host.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        host.layoutSubtreeIfNeeded()
        var open = [host.layer].compactMap(\.self)
        while let layer = open.popLast() {
            if "\(type(of: layer))" == "CABackdropLayer" { return true }
            open += layer.sublayers ?? []
        }
        return false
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
    func `the glass of the system is there only when it is wanted and in front`() {
        #expect(Self.hasGlass(isGlass: true, isInFront: true))
        #expect(!Self.hasGlass(isGlass: true, isInFront: false))
        #expect(!Self.hasGlass(isGlass: false, isInFront: true))
    }

    @Test
    func `without glass there is a border, but nothing around it`() {
        let drawing = Self.drawing(isGlass: false)
        #expect(drawing.isPainted(25, 45) && drawing.isPainted(50, 69))
        #expect([19, 70, 71, 75, 80].allSatisfy { drawing.brightness(50, $0) == 255 })
        #expect([20, 24, 75, 80].allSatisfy { drawing.brightness($0, 45) == 255 })
    }
}

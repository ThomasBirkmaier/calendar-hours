import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@Suite("Where things stand in a widget of any size")
struct WidgetMeasuresTests {
    private static let feet = [18.0, 31, 63.5, 84, 92, 112.5, 128, 133, 152, 154, 158]

    /// Returns the measures of a widget of some height.
    private static func measures(_ height: Double) -> WidgetMeasures {
        let size = CGSize(width: 364, height: height)
        return WidgetMeasures(size: size, grid: PixelGrid(density: 2))
    }

    @Test
    func `in the drawn size everything stands where it was drawn`() {
        let measures = Self.measures(170)
        for foot in Self.feet {
            #expect(abs(measures.height(of: foot) - foot) < 0.001)
        }
    }

    @Test(arguments: [141.0, 148, 155, 158, 162, 165, 182])
    func `in another size the edges keep their distance and the order stays`(height: Double) {
        let measures = Self.measures(height)
        #expect(measures.height(of: 31) == 31)
        #expect(abs(height - measures.height(of: 154) - 16) < 0.001)
        let places = Self.feet.map(measures.height)
        #expect(zip(places, places.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test
    func `a line lies around a middle between two pixels and is never narrower than nothing`() {
        let measures = Self.measures(170)
        let line = measures.line(at: 133.2, height: 16, from: 16, to: 154)
        #expect(line == CGRect(x: 16, y: 125, width: 138, height: 16))
        #expect(measures.line(at: 133, height: 16, from: 20, to: 10).width == 0)
    }

    @Test(arguments: [1.0, 2, 3, 1.909677, 2.729032])
    func `bars of every look lie on the same whole pixels`(density: Double) {
        let grid = PixelGrid(density: density)
        let size = CGSize(width: 364, height: 155)
        let measures = WidgetMeasures(size: size, grid: grid)
        let looks = [LaneLook.hours, .rate]
            .map { look in
                let box = measures.line(at: 97.3, height: look.height, from: 16, to: 242)
                let bar = Bar(part: 0.4, thickness: look.thickness, grid: grid)
                // A shape knows only its own box, which begins at zero.
                let path = bar.path(in: CGRect(origin: .zero, size: box.size))
                return path.boundingRect.offsetBy(dx: box.minX, dy: box.minY)
            }
        #expect(abs(looks[0].minY - looks[1].minY) < 0.0001)
        #expect(abs(looks[0].maxY - looks[1].maxY) < 0.0001)
        for edge in [looks[0].minX, looks[0].maxX, looks[0].minY, looks[0].maxY] {
            #expect(abs(edge * density - (edge * density).rounded()) < 0.0001)
        }
    }
}

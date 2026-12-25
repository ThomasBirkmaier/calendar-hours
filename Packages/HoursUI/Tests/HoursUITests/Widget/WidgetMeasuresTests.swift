import CoreGraphics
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
}

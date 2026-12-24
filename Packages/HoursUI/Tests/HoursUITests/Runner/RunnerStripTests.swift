import CoreGraphics
import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("The size of the runner")
struct RunnerStripTests {
    private static let strip = Box(left: 0, top: 500, width: 400, height: 200)

    @Test(arguments: [
        (0.0, 64.0, 26.0), (1, 41, 26), (2, 25, 5), (0.5, 52.5, 26), (-1, 64, 26),
    ])
    func `it frames the period around the cursor`(zoom: Double, width: Double, foot: Double) {
        let runner = Runner(at: 200, on: Self.strip, zoom: zoom)
        #expect(runner.box.midX == 200 && runner.box.width == width)
        #expect(runner.box.minY == 504.5 && runner.box.maxY == 700 + foot)
        #expect(runner.base == 700)
    }
}

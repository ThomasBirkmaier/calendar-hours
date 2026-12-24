import CoreGraphics
import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("The size of the runner")
struct RunnerStripTests {
    private static let strip = Box(left: 0, top: 500, width: 400, height: 200)

    @Test(arguments: [
        (0.0, 64.0, 26.0), (1, 41, 26), (2, 25, 5), (0.5, 52.5, 26), (3, 25, 5),
    ])
    func `it frames the period around the cursor`(zoom: Double, width: Double, foot: Double) {
        let runner = Runner(at: 200, on: Self.strip, zoom: zoom)
        #expect(runner.box.midX == 200 && runner.box.width == width)
        #expect(runner.box.minY == 504.5 && runner.box.maxY == 700 + foot)
        #expect(runner.base == 700)
    }

    @Test(arguments: [(0.0, 16.0, 9.5), (1, 8, 7), (2, 8, 5)])
    func `its corners and its rim fit its width`(zoom: Double, radius: Double, rim: Double) {
        let runner = Runner(at: 200, on: Self.strip, zoom: zoom)
        #expect(runner.radius == radius && runner.rim == rim)
    }

    @Test(arguments: [56.0, 60, 65, 70])
    func `a week that two fingers pull wider stays clear of the rim`(width: Double) {
        let zoom = StripScale(Pose(lastWeek: 52), in: Self.strip).zoom(forWidth: width)
        let runner = Runner(at: 200, on: Self.strip, zoom: zoom)
        #expect(runner.box.width >= width + 7)
    }
}

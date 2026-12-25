import CoreGraphics
import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("Lines on whole pixels")
struct PixelGridTests {
    /// A place in the middle of a pixel, one that has lost its last digits, and others.
    private static let places = [0.5, 2.1666666666666665, 7.249999999, 100.4, 241.795204513]

    @Test(arguments: [1.0, 2, 3], places)
    func `the views round as the strip does`(density: Double, place: Double) {
        let grid = PixelGrid(density: density)
        let pixels = Pixels(density: density)
        #expect(grid.edge(near: place) == pixels.edge(near: place))
        for width in [LineWidth.hair, LineWidth.target, LineWidth.now] {
            #expect(grid.width(width) == pixels.width(width))
            let middle = grid.edge(around: place, width: width) + grid.width(width) / 2
            #expect(abs(middle - pixels.middle(near: place, width: width)) < 0.000001)
        }
    }

    @Test
    func `the views have the lines of the strip`() {
        #expect(LineWidth.hair == Design.Line.hair)
        #expect(LineWidth.fine == Design.Line.fine)
        #expect(LineWidth.plain == Design.Line.plain)
        #expect(LineWidth.target == Design.Line.target)
        #expect(LineWidth.now == Design.Line.now)
    }

    @Test
    func `both ends of a line lie between two pixels`() {
        let line = PixelGrid(density: 3).level(10, from: 5.2, to: 20.4, width: LineWidth.hair)
        #expect(abs(line.minX - 16.0 / 3) < 0.000001 && abs(line.maxX - 61.0 / 3) < 0.000001)
    }

    @Test
    func `a line keeps its width and has no negative length`() {
        let grid = PixelGrid(density: 3)
        let level = grid.level(10, from: 20, to: 5, width: LineWidth.hair)
        #expect(level.width == 0 && abs(level.height - 1.0 / 3) < 0.000001)
        let upright = grid.upright(10, from: 4, to: 24, width: LineWidth.target)
        #expect(abs(upright.width - 4.0 / 3) < 0.000001 && upright.height == 20)
    }
}

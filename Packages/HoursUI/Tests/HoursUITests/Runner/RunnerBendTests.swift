import CoreGraphics
import SwiftUI
import Testing

@testable import HoursUI

@Suite("The picture in the rim of the glass")
struct RunnerBendTests {
    private let runner = Runner.wide
    private let bend = RunnerBend(.wide)

    @Test
    func `inside of the rim everything stays where it is`() {
        for left in [40.0, 50, 60] {
            let point = CGPoint(x: left, y: 30)
            #expect(bend.place(of: point) == point)
        }
    }

    @Test
    func `the edge shows what lies almost half of the rim further in`() {
        #expect(abs(bend.place(of: CGPoint(x: 29.6, y: 80)).x - 20) < 0.001)
        #expect(abs(bend.place(of: CGPoint(x: 70.4, y: 80)).x - 80) < 0.001)
    }

    @Test
    func `a picture seen at a depth lies further in by the shift of that depth`() {
        for seen in stride(from: 0.0, through: 1, by: 0.1) {
            let depth = seen + 0.48 * (1 - seen) * (1 - seen)
            let place = bend.place(of: CGPoint(x: 20 + 20 * depth, y: 80))
            #expect(abs(place.x - (20 + 20 * seen)) < 0.001)
        }
    }

    @Test
    func `nothing changes its order on the way through the glass`() {
        let places = stride(from: 10.0, through: 90, by: 0.25)
            .map { bend.place(of: CGPoint(x: $0, y: 80)).x }
        #expect(zip(places, places.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test
    func `the edge raises what stands high above the base line the most`() {
        let edge = 29.6
        #expect(abs(bend.place(of: CGPoint(x: edge, y: 30)).y - (30 - 50 * 0.064)) < 0.001)
        #expect(bend.place(of: CGPoint(x: edge, y: 80)).y == 80)
        #expect(bend.place(of: CGPoint(x: 40, y: 30)).y == 30)
    }

    @Test
    func `nothing below the base line is bent`() {
        let point = CGPoint(x: 30, y: 85)
        #expect(bend.place(of: point) == point)
    }

    @Test
    func `an outline that does not come into the rim stays the same`() {
        let path = Path(CGRect(x: 40, y: 30, width: 20, height: 40))
        #expect(bend.outline(of: path) == path)
    }

    @Test
    func `an outline that comes into the rim follows each of its points`() {
        let path = Path(CGRect(x: 30, y: 30, width: 20, height: 50))
        let bounds = bend.outline(of: path).boundingRect
        let corner = bend.place(of: CGPoint(x: 30, y: 30))
        #expect(abs(bounds.minX - corner.x) < 0.001 && abs(bounds.minY - corner.y) < 0.001)
        #expect(bounds.maxX == 50 && bounds.maxY == 80)
    }

    @Test(arguments: [(30.0, 50.0), (50, 30), (10, 90), (90, 10)])
    func `a straight line stays within a tenth of a point of its curve`(
        left: Double,
        right: Double,
    ) {
        let start = CGPoint(x: left, y: 30)
        let points =
            [bend.place(of: start)] + bend.points(from: start, to: CGPoint(x: right, y: 40))
        for step in 0...400 {
            let part = Double(step) / 400
            let place = bend.place(of: CGPoint(x: left + (right - left) * part, y: 30 + 10 * part))
            let lines = zip(points, points.dropFirst())
            #expect(lines.contains { isNear(place, from: $0, to: $1) })
        }
    }

    /// Returns whether a point lies within a tenth of a point of a line.
    private func isNear(_ point: CGPoint, from start: CGPoint, to end: CGPoint) -> Bool {
        let (width, height) = (end.x - start.x, end.y - start.y)
        let square = width * width + height * height
        guard square > 0 else { return hypot(point.x - start.x, point.y - start.y) < 0.1 }
        let way = (point.x - start.x) * width + (point.y - start.y) * height
        let part = min(max(way / square, 0), 1)
        return hypot(point.x - start.x - part * width, point.y - start.y - part * height) < 0.1
    }
}

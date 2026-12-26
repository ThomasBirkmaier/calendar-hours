import HoursCore
import Testing

@testable import HoursScreen

struct BendTests {
    /// Where the glass of a single week begins and ends, with rims of 9.5 points.
    private static let (left, right, rim) = (188.0, 252.0, 9.5)

    private func bend(_ pose: Pose = .resting()) -> Bend {
        let scale = StripScale(pose)
        return Bend(RunnerShape(on: scale), on: scale)
    }

    private func seen(_ left: Double, _ top: Double = 570, _ pose: Pose = .resting()) -> Spot {
        bend(pose).seen(Spot(left: left, top: top))
    }

    @Test
    func `each place in a rim shows what lies deeper by a round edge`() {
        for place in stride(from: 0.0, through: Self.rim, by: 0.25) {
            let part = 1 - place / Self.rim
            // What the light brings to a place of the rim, and the way back from there.
            let depth = place + 0.48 * Self.rim * part * part
            #expect(abs(seen(Self.left + depth).left - Self.left - place) < 1e-6)
            #expect(abs(seen(Self.right - depth).left - Self.right + place) < 1e-6)
        }
    }

    @Test
    func `between the rims everything is where it is`() {
        for place in [197.5, 204, 220, 242.5] {
            #expect(seen(place, 400) == Spot(left: place, top: 400))
        }
    }

    @Test
    func `what lies at the very edge is not seen, and nothing leaps or turns around`() {
        #expect(seen(Self.left + 4.5).left < Self.left && seen(Self.right - 4.5).left > Self.right)
        #expect(seen(Self.left + 4.6).left > Self.left && seen(Self.right - 4.6).left < Self.right)
        let places = stride(from: 180.0, through: 260, by: 0.002).map { seen($0, 400) }
        for (one, next) in zip(places, places.dropFirst()) {
            #expect(one.left < next.left && next.left - one.left < 0.05)
            #expect(abs(next.top - one.top) < 0.1)
        }
    }

    @Test
    func `level lines rise towards the edge, and more the higher they are`() {
        // At the very edge by 0.0032 of their height for each point of the rim.
        let part = 1 / (1 - 0.0032 * Self.rim)
        let edge = Self.left + 0.48 * Self.rim
        #expect(abs(seen(edge, 470).top - (570 - 100 * part)) < 1e-6)
        #expect(abs(seen(edge, 370).top - (570 - 200 * part)) < 1e-6)
        #expect(seen(edge, 570).top == 570)
    }

    @Test
    func `below the line of the columns nothing rises, and all moves outwards as on this line`() {
        let left = seen(190, 570).left
        #expect(left < 190)
        #expect(seen(190, 570.2) == Spot(left: left, top: 570.2))
        #expect(seen(190, 610) == Spot(left: left, top: 610))
    }

    @Test
    func `on the days on site nothing rises, and the rims bend half as much`() {
        let pose = Pose.resting(.attendance(.week))
        let edge = seen(Self.left + 0.24 * Self.rim, 400, pose)
        #expect(abs(edge.left - Self.left) < 1e-6 && edge.top == 400)
        #expect(seen(Self.left + 2, 400, pose).left < Self.left)
    }

    @Test
    func `in a year nothing rises, because its weeks rest in the rims`() {
        // On the way there the edges sink evenly to their height.
        let heights = [1, 2, 3, 4, 5.0]
            .map { zoom in
                let pose = Pose.resting(.hours(.year)).with(.zoom, zoom)
                let left = RunnerShape(on: StripScale(pose)).box.left
                #expect(seen(left + 1, 400, pose).left < left)
                return 400 - seen(left + 1, 400, pose).top
            }
        #expect(heights == heights.sorted(by: >) && heights[3] > 0 && heights[4] == 0)
    }

    @Test
    func `the rims follow the glass while it changes`() {
        for grasp in [0, 0.5, 1] {
            for zoom in [0, 0.5, 1, 3, 5.0] {
                let pose = Pose.resting().with(.grasp, grasp).with(.zoom, zoom)
                let shape = RunnerShape(on: StripScale(pose))
                let depth = 0.48 * shape.rim
                #expect(abs(seen(shape.box.left + depth, 570, pose).left - shape.box.left) < 1e-6)
                let inside = shape.box.left + shape.rim
                #expect(seen(inside, 570, pose).left == inside)
            }
        }
    }
}

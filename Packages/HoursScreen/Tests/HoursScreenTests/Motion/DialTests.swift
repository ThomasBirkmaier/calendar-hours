import Testing

@testable import HoursScreen

struct DialTests {
    /// The strip of a large phone at a zoom.
    private func scale(_ zoom: Double) -> StripScale {
        StripScale(Pose.resting().with(.zoom, zoom))
    }

    @Test(
        arguments: zip(
            [(0, 0), (0, 14), (0, 42), (1, 0), (2, 0), (5, 0)] as [(Double, Double)],
            [0.5, 0.25, 0.125, 0.1484, 0, 0],
        )
    )
    func `narrow weeks and weeks that run past hold the cursor less`(
        strip: (zoom: Double, speed: Double),
        depth: Double,
    ) {
        #expect(abs(scale(strip.zoom).dial(at: strip.speed).depth - depth) < 1e-4)
    }

    @Test
    func `the strip goes slower around the middle of a week and faster between two`() {
        let dial = Dial(depth: 0.5)
        #expect([4.0, 4.5, -3].map(dial.seen) == [4, 4.5, -3])
        #expect(abs(dial.seen(from: 4.25) - 4.1704) < 1e-4)
        #expect(abs(dial.seen(from: 4.75) - 4.8296) < 1e-4)
        #expect(abs(dial.seen(from: 4.001) - 4.0005) < 1e-6)
    }

    @Test(arguments: [0, 0.15, 0.5], [-2.0, 0, 0.001, 0.2, 0.499, 0.5, 0.73, 1_345.31])
    func `a finger finds the place at which the strip is seen`(depth: Double, week: Double) {
        let dial = Dial(depth: depth)
        #expect(abs(dial.seen(from: dial.place(seen: week)) - week) < 1e-9)
    }
}

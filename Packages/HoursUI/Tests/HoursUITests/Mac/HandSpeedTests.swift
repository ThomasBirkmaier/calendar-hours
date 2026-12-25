import Testing

@testable import HoursUI

@Suite("How fast a hand moves the strip")
struct HandSpeedTests {
    /// Returns the speed after 0.2 s in which the strip has gone evenly.
    private static func speed(points: Double, weeks: Double) -> HandSpeed {
        (0...20)
            .reduce(into: HandSpeed()) { speed, step in
                let time = Double(step) / 100
                speed.note(500 + points * time, week: 40 + weeks * time, at: time)
            }
    }

    @Test
    func `a hand hands its speed over`() {
        let speed = Self.speed(points: -600, weeks: -10)
        #expect(abs(speed.push(at: 0.2) + 600) < 0.001)
    }

    @Test
    func `only the last moments count`() {
        var speed = Self.speed(points: 100, weeks: 2)
        for step in 1...10 {
            speed.note(520 - 9 * Double(step), week: 40, at: 0.2 + Double(step) / 100)
        }
        #expect(abs(speed.push(at: 0.3) + 900) < 0.001)
    }

    @Test(arguments: [(0.26, true), (0.275, false)])
    func `a hand that has come to rest hands nothing over`(time: Double, pushes: Bool) {
        let speed = Self.speed(points: 600, weeks: 10)
        #expect((speed.push(at: time) > 0) == pushes)
    }

    @Test
    func `a single place has no speed`() {
        var speed = HandSpeed()
        #expect(speed.push(at: 0) == 0)
        speed.note(20, week: 3, at: 0)
        #expect(speed.push(at: 0) == 0)
    }

    @Test
    func `no push leads over more than ninety weeks in a second`() {
        let speed = Self.speed(points: 6_000, weeks: 180)
        #expect(abs(speed.push(at: 0.2) - 3_000) < 0.001)
    }
}

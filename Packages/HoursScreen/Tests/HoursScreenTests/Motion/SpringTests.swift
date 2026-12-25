import Foundation
import Testing

@testable import HoursScreen

struct SpringTests {
    /// Steps the equation of a damped spring with mass 1 in tiny steps, as a second opinion.
    private func stepped(_ start: Moving, stiffness: Double, ratio: Double, _ seconds: Double)
        -> Moving
    {
        var now = start
        let step = 0.00001
        for _ in 0..<Int((seconds / step).rounded()) {
            let friction = 2 * ratio * stiffness.squareRoot() * now.speed
            now.speed += (-stiffness * now.value - friction) * step
            now.value += now.speed * step
        }
        return now
    }

    @Test(arguments: [0.0, 0.05, 0.1, 0.28], [0.05, 0.2, 0.4])
    func `the formula agrees with a spring that is stepped`(bounce: Double, seconds: Double) {
        let start = Moving(value: -1, speed: 4)
        let spring = Spring(duration: 0.41, bounce: bounce)
        let stiffness = pow(2 * Double.pi / 0.41, 2)
        let known = stepped(start, stiffness: stiffness, ratio: 1 - bounce, seconds)
        let found = spring.state(of: start, to: 0, after: seconds)
        #expect(abs(found.value - known.value) < 0.001)
        #expect(abs(found.speed - known.speed) < 0.02)
    }

    @Test(arguments: [0.0, 0.1, 0.28], [-6.0, 0, 6])
    func `from the time of rest on nothing is left to be seen`(bounce: Double, speed: Double) {
        for away in [0.0, 1, 200] {
            let start = Moving(value: away, speed: speed)
            let spring = Spring(duration: 0.41, bounce: bounce)
            let rest = spring.restTime(of: start, to: 0)
            for later in stride(from: 0, through: 0.5, by: 0.01) {
                let left = spring.state(of: start, to: 0, after: rest + later).value
                #expect(abs(left) < 0.00051)
            }
            #expect(rest < 2)
        }
    }

    @Test
    func `a push away from the goal is a movement too`() {
        let spring = Spring(duration: 0.41, bounce: 0)
        let push = Moving(value: 0, speed: 6)
        let rest = spring.restTime(of: push, to: 0)
        #expect(spring.state(of: push, to: 0, after: rest / 5).value > 0.05)
        #expect(spring.restTime(of: Moving(value: 0), to: 0) == 0)
    }

    @Test(
        arguments: [
            (.calendar, 0.42), (.calendarHours, 0.57), (.list, 0.48), (.lines, 0.48),
            (.hours, 0.5), (.passing, 0.5), (.evenness, 0.5),
        ] as [(Pose.Part, Double)]
    )
    func `everything about hours comes and goes without a swing`(part: Pose.Part, seconds: Double) {
        #expect(Spring.moving(part, over: 0) == Spring(duration: seconds, bounce: 0))
    }

    @Test
    func `a far way takes longer than a near one, but not as much longer as it is`() {
        let near = Spring.moving(.week, over: 6)
        let far = Spring.moving(.week, over: 7)
        #expect(near == Spring.moving(.week, over: 0))
        #expect(far == Spring.moving(.week, over: 200))
        let times = [near, far].map { $0.restTime(of: Moving(value: 40), to: 0) }
        #expect(times[0] < times[1] && times[1] < 2 * times[0])
    }
}

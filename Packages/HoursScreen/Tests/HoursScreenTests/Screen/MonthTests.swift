import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct MonthTests {
    private func month(_ screen: Screen, at moment: Date) -> Double {
        screen.pose(at: moment).month
    }

    @Test
    func `the month on show is that of the day that is read`() {
        var screen = Screen.on()
        let october = Double(Months.number(of: Month(10, of: 2_026)))
        #expect(month(screen, at: start) == october)
        screen.take(.tap(.hours(.month)), at: start)
        screen.take(.move(-10), at: start)
        #expect(month(screen, at: start + 3) == october - 10)
        #expect(Months.month(Int(october) - 10) == screen.place.period(.month))
    }

    @Test
    func `the frame leaves for the next month while a finger leads the cursor into it`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.month)), at: start)
        let first = month(screen, at: start + 3)
        screen.scroll(.touched(0), at: start + 3)
        screen.scroll(.moved(38 * 4), at: start + 3)
        #expect(month(screen, at: start + 3) == first)
        let months = (0...120).map { month(screen, at: start + 3 + Double($0) * frame) }
        #expect(zip(months, months.dropFirst()).allSatisfy { $0 <= $1 && $1 - $0 < 0.1 })
        #expect(months.last.map { abs($0 - first - 1) < 0.001 } == true)
    }

    @Test
    func `a far way of the frame takes as long as that of the weeks below it`() {
        for count in [1, 9] {
            var screen = Screen.on()
            screen.take(.tap(.hours(.month)), at: start)
            screen.take(.move(count), at: start + 3)
            let (before, after) = (screen.pose(at: start + 3), screen.pose(at: start + 9))
            for step in 1...6 {
                let pose = screen.pose(at: start + 3 + Double(step) / 10)
                let weeks = (pose.week - before.week) / (after.week - before.week)
                let months = (pose.month - before.month) / (after.month - before.month)
                #expect(abs(weeks - months) < 0.001)
            }
        }
    }
}

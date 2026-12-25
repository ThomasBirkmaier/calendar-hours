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
    func `nothing of a month flashes while the strip passes it`() {
        var screen = Screen.on()
        for (tap, unit) in [(start, Period.Unit.year), (start + 3, .week)] {
            screen.take(.tap(.hours(.year)), at: tap)
            #expect(screen.place.unit == unit)
            let way = stride(from: tap, to: tap + 1, by: frame).map { screen.pose(at: $0) }
            #expect(way.allSatisfy { $0.oneMonth == 0 })
            // At both ends there is no month to pass.
            #expect(way.allSatisfy { $0.passing == ($0.hasNoMonth ? 0 : 1) })
            #expect(way.count { !$0.hasNoMonth } > 20)
        }
    }

    @Test
    func `a month is there as soon as the strip goes to it, also between two fingers`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start)
        screen.take(.tap(.hours(.month)), at: start + 3)
        #expect(screen.pose(at: start + 3).passing == 0 && screen.pose(at: start + 6).oneMonth == 1)
        screen.take(.tap(.hours(.month)), at: start + 6)
        #expect(screen.pose(at: start + 6.1).passing == 0)
        screen.pinch(.begins, at: start + 9)
        screen.pinch(.moves(0.68), at: start + 9)
        #expect(screen.pose(at: start + 10).passing == 0)
        #expect(screen.pose(at: start + 10).oneMonth > 0.9)
        screen.pinch(.moves(1), at: start + 10)
        screen.pinch(.ends, at: start + 10)
        #expect(screen.rests(soonAfter: start + 10) && screen.pose(at: start + 12).passing == 0)
    }

    @Test
    func `who turns back halfway to a year sees the month come evenly`() {
        var screen = Screen.on()
        screen.take(.tap(.hours(.year)), at: start)
        screen.take(.tap(.hours(.month)), at: start + 0.15)
        let shares = (0...120).map { screen.pose(at: start + 0.15 + Double($0) * frame).oneMonth }
        #expect(shares.first == 0 && shares.last.map { $0 > 0.99 } == true)
        #expect(zip(shares, shares.dropFirst()).allSatisfy { abs($0 - $1) < 0.12 })
    }

    @Test
    func `a far way of the frame takes as long as that of the weeks below it`() {
        for count in [1, 9] {
            var screen = Screen.on()
            screen.take(.tap(.hours(.month)), at: start)
            screen.take(.move(count), at: start + 3)
            let motion = screen.motion
            let (before, after) = (motion.pose(at: start + 3), motion.pose(at: start + 9))
            for step in 1...6 {
                let pose = motion.pose(at: start + 3 + Double(step) / 10)
                let weeks = (pose.week - before.week) / (after.week - before.week)
                let months = (pose.month - before.month) / (after.month - before.month)
                #expect(abs(weeks - months) < 0.001)
            }
        }
    }

    /// A frame that goes over months of four and of five weeks is a little earlier or later than
    /// the weeks below it, which also hold the cursor for a short moment.
    @Test(arguments: [(2, 0.03), (4, 0.03), (5, 0.03), (6, 0.03), (7, 0.03), (13, 0.31)])
    func `the week at the cursor stays inside the frame on every way to another month`(
        way: Int,
        nearly: Double,
    ) {
        for day in stride(from: 0, to: 365, by: 7) {
            var opened = Screen.on(Day(1, 1, 2_026).advanced(by: day))
            opened.take(.tap(.hours(.month)), at: start)
            for weeks in [-way, way] {
                var screen = opened
                let week = Weeks.number(of: screen.place.day) + weeks
                screen.take(.visit(week: week), at: start + 3)
                for step in 0...30 {
                    let pose = screen.pose(at: start + 3 + Double(step) / 30)
                    let framed = Framed(pose).weeks
                    let bounds = framed.first - nearly...framed.last + nearly
                    #expect(bounds.contains(pose.week))
                }
            }
        }
    }
}

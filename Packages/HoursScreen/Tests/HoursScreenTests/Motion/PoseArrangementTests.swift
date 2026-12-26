import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct PoseArrangementTests {
    private let training = CalendarID("Training")

    @Test(arguments: [
        (Arrangement.column, 0.0, 0.0), (.page, 1, 0), (.sheet, 1, 1),
    ])
    func `a place has a pose in each arrangement`(
        arrangement: Arrangement,
        page: Double,
        sheet: Double,
    ) {
        let pose = Pose.resting(in: arrangement)
        #expect(pose.page == page && pose.sheet == sheet)
        // The days stand there without being open, and a week that is open stays so.
        #expect(pose.opening == 0 && pose.standing == page)
        #expect(Pose.resting(.hours(.week), in: arrangement).opening == 1)
        #expect(Pose.resting(.hours(.week), in: arrangement).standing == 1)
    }

    @Test
    func `the strip shows the same in each arrangement`() {
        for open in [
            Place.Open.hours(.month), .hours(.year), .attendance(.week), .remaining, .others(.year),
            .other(training, .month),
        ] {
            let column = Pose.resting(open)
            for arrangement in [Arrangement.page, .sheet] {
                var pose = Pose.resting(open, in: arrangement)
                // Only the list of the calendars and their events belong to the column.
                #expect(pose.list == 0 && pose.events == 0)
                (pose.list, pose.events) = (column.list, column.events)
                (pose.page, pose.sheet) = (0, 0)
                #expect(pose == column)
            }
        }
    }

    @Test
    func `days on site open above the strip only in the column`() {
        let ways = [0.0, 0.5, 1].map { Pose.resting(.attendance(.week)).with(.page, $0) }
        #expect(ways.map(\.shareAbove) == [1, 0.5, 0])
        #expect(ways.allSatisfy { $0.share == 1 })
    }

    @Test(arguments: [Pose.Part.page, .sheet])
    func `another arrangement comes as the days of an open week do`(part: Pose.Part) {
        var motion = Motion(at: Pose())
        motion.go(.opening, to: 1, at: start, atOnce: false)
        motion.go(part, to: 1, at: start, atOnce: false)
        for seconds in stride(from: 0, through: 1, by: frame) {
            let pose = motion.pose(at: start + seconds)
            #expect(pose[part] == pose.opening && pose[part] <= 1)
        }
    }
}

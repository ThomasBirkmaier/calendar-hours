import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The week in a window that is narrow and very high, as on a screen that stands upright.
struct HighWindowTests {
    private static let widths = [400.0, 440, 520, 679]
    private static let heights = [600.0, 1_227, 1_562, 1_892, 2_552, 3_052]

    /// Returns a scenario with an ordinary week.
    private static func week() -> Scenario {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(12, 10, 2_026)...Day(16, 10, 2_026))
        return scenario
    }

    @Test(arguments: widths)
    func `the week opens downwards, and its last day comes loose from the line first`(
        width: Double
    ) {
        for height in stride(from: 600.0, through: 3_052, by: 7) {
            let room = Room.window(Size(width: width, height: height))
            let opening = room.opening(.rows(7))
            #expect(room.way(onSite: 0) > 100 && room.base - room.rest.strip < 244.001)
            #expect(opening.middle(of: 6) - opening.line > opening.clear)
        }
    }

    @Test(arguments: widths, heights)
    func `the week is drawn on the whole way to its days`(width: Double, height: Double) {
        let drawing = Self.week().drawings(in: .window(Size(width: width, height: height)))
        for step in 0...20 {
            let pose = Pose.resting().with(.opening, Double(step) / 20)
            #expect(!drawing(pose).marks.isEmpty)
        }
    }

    @Test(arguments: [Size(width: 540, height: 1_838), Size(width: 3_008, height: 1_610)])
    func `a window that gets another size at once draws the week on the whole way`(size: Size) {
        let scenario = Self.week()
        var screen = scenario.screen(in: .window(Size(width: 440, height: 850)), after: [])
        screen.adapt(to: .window(size), at: start)
        let drawing = scenario.drawings(in: screen.room)
        for seconds in stride(from: 0, through: 2, by: frame) {
            #expect(!drawing(screen.pose(at: start + seconds)).marks.isEmpty)
        }
    }
}

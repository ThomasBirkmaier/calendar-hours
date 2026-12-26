import HoursCore
import Testing

@testable import HoursScreen

/// The names of the months on the way of a window from the column to a page.
struct NamesOnWayTests {
    @Test(arguments: [Place.Open.attendance(.month), .remaining, .attendance(.week)])
    func `they go down before a date comes above them`(open: Place.Open) {
        let day = Day(14, 10, 2_026)
        let (room, picture) = (Room.window(860), Scenario().picture)
        let month = open == .attendance(.week) ? 0 : 1
        var seen = [0, 0]
        for page in stride(from: 0, through: 1, by: 0.02) {
            let pose = Pose.resting(open, on: day).with(.page, page)
            let scale = StripScale(pose, telling: day, in: room.stripSpace(pose), on: room.pixels)
            let dates = WeekLabels(scale: scale, texts: picture.texts, present: picture.present)
                .marks(of: scale.visible)
            let hasDates = dates.contains { $0.opacity > 0 }
            let isDown = MonthLabels(scale: scale, texts: picture.texts)
                .labels()
                .compactMap(\.name.label?.foot)
                .allSatisfy { abs($0 - scale.base - 39) < 1e-9 }
            #expect(isDown || !hasDates || month == 0, "\(page)")
            seen[hasDates ? 1 : 0] += 1
        }
        // In the column only a month has no dates.
        #expect((seen[0] > 5) == (month == 1) && seen[1] > 5)
    }
}

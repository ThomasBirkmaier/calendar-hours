import HoursCore
import Testing

@testable import HoursScreen

/// That no two texts of the strip can meet.
struct LabelRoomTests {
    private static let widths = [320.0, 375, 402, 440, 1_024]
    private static let opens: [Place.Open?] = [
        nil, .hours(.month), .hours(.year), .attendance(.week), .attendance(.month),
        .attendance(.year),
    ]

    private let today: Day
    private let picture: StripPicture

    init() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(17, 8, 2_026)...Day(27, 11, 2_026))
        today = scenario.today
        picture = scenario.picture
    }

    /// Returns the texts below the weeks and in them, and those of the months.
    ///
    /// The letters of the weekdays are missing, because there the strip fades.
    private func labels(_ scale: StripScale) -> (weeks: [Label], months: [Label]) {
        let texts = picture.texts(in: scale.pose)
        let months = MonthLabels(scale: scale, texts: texts).labels()
        return (
            picture.labels(on: scale).filter(\.isSeen).compactMap(\.label),
            (months.map(\.name) + months.compactMap(\.figure)).filter(\.isSeen).compactMap(\.label),
        )
    }

    /// Returns the largest part that two of some spaces share, or 0 when none do.
    private func overlap(_ boxes: [Box]) -> Double {
        let sorted = boxes.sorted { $0.left < $1.left }
        return sorted.enumerated()
            .flatMap { index, one in
                sorted.dropFirst(index + 1).prefix { $0.left < one.right }.map(one.overlap)
            }
            .reduce(0, max)
    }

    @Test(arguments: opens, widths)
    func `at rest no label has a part of the room of another one`(
        open: Place.Open?,
        width: Double,
    ) {
        for week in [0, 1, 2, 3] {
            let day = today.advanced(by: 7 * week)
            let scale = StripScale(.resting(open, on: day), telling: day, width: width)
            let (weeks, months) = labels(scale)
            #expect(weeks.count + months.count > 5 && weeks.allSatisfy { $0.drawn != nil })
            #expect(overlap((weeks + months).map(\.room)) < 0.001)
        }
    }

    /// On the way from a few weeks to a month, the room of a date keeps its width while the weeks
    /// get narrower.
    @Test(arguments: [320.0, 402, 1_024], [0.0, 1])
    func `on no way between two lengths does a text meet another one`(width: Double, share: Double)
    {
        for step in 0...25 {
            for (way, passing) in [(-1.4, 0.0), (0.0, 0), (0.5, 0), (1.2, 1)] {
                let rest = Pose.resting(.hours(.month)).with(.passing, passing).with(.share, share)
                let pose = rest.with(.zoom, Double(step) / 5).with(.week, rest.week + way)
                let (weeks, months) = labels(StripScale(pose, telling: today, width: width))
                #expect(overlap((weeks + months).compactMap(\.drawn)) < 0.001)
            }
        }
    }

    @Test
    func `no name rises into hours that are still seen on the way to the days on site`() {
        for step in 0...50 {
            let pose = Pose.resting(.hours(.month)).with(.share, Double(step) / 50)
            let scale = StripScale(pose, telling: today)
            let labels = picture.labels(on: scale).compactMap(\.label)
            let hours = labels.filter { $0.room.top > scale.base }
            let names = picture.runner(on: scale).months.compactMap(\.name.label)
            #expect(names.count == 3 && (hours.count == 5) == (step < 20))
            for name in names {
                #expect(hours.allSatisfy { $0.room.overlap(with: name.room) < 0 })
            }
        }
    }
}

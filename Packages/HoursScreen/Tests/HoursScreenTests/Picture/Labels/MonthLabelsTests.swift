import HoursCore
import Testing

@testable import HoursScreen

struct MonthLabelsTests {
    private let today = Day(14, 10, 2_026)

    /// The month of today and the 47 before it.
    private var months: [Period] {
        let number = Months.number(of: today.month)
        return (number - 47...number).map(Months.month)
    }

    /// Returns the months that are seen, with what is known of them.
    private func labels(_ scale: StripScale, _ facts: Facts? = nil) -> [MonthLabel] {
        let texts = StripTexts(facts ?? .none(on: today), .british)
        return MonthLabels(scale: scale, texts: texts).labels()
    }

    /// Returns the names that are seen.
    private func names(_ scale: StripScale) -> [Mark] { labels(scale).map(\.name) }

    /// Returns the scale of a year at its first week.
    private func year(_ number: Int, width: Double = 440) -> StripScale {
        StripScale(.resting(.hours(.year), on: Day(4, 1, number)), width: width)
    }

    @Test
    func `the name of a month stands behind its line and leaves the next one alone`() {
        let scale = StripScale(.resting())
        let labels = names(scale).compactMap(\.label)
        #expect(
            labels.map(\.texts) == [
                ["September", "Sep"], ["October", "Oct"], ["November", "Nov"],
            ]
        )
        #expect(labels.allSatisfy { $0.side == .leading })
        // The line of October stands at 80 and that of November at 360.
        #expect(labels.map { $0.room.left.rounded() } == [12, 88, 368])
        #expect(labels.map { $0.room.right.rounded() } == [72, 352, 434])
        #expect(labels.allSatisfy { abs(($0.room.top + $0.room.bottom) / 2 + 4.7 - 609) < 1e-9 })
    }

    @Test
    func `the month of which the figures tell stands out`() {
        // The first of January lies in the week of a Thursday in December.
        let first = Day(1, 1, 2_027)
        let pose = Pose.resting(.hours(.month), on: first)
        for (day, month) in [(first, "January"), (Day(31, 12, 2_026), "December")] {
            let names = names(StripScale(pose, telling: day))
            let read = names.filter { $0.label?.style == Design.Label.read }
            #expect(read.map(\.label?.texts.first) == [month])
            #expect(names.allSatisfy { ($0.tone == .ink) == read.contains($0) })
            #expect(names.count { $0.tone == .soft } >= 2)
        }
    }

    @Test
    func `the name of a month stays on the screen while a part of the month does`() {
        let number = Weeks.first(in: Period(.month, containing: today))
        for step in 0...40 {
            let pose = Pose.resting().with(.week, Double(number) + Double(step) / 10)
            let labels = names(StripScale(pose)).compactMap(\.label)
            #expect(labels.allSatisfy { $0.room.left >= 12 && $0.room.right <= 434 })
            #expect(labels.contains { $0.texts == ["October", "Oct"] })
        }
    }

    @Test
    func `the frame around a month crosses no name, whichever of its weeks is read`() {
        for month in months {
            for week in Weeks.touching(month) {
                let day = Weeks.thursday(of: Weeks.first(in: month))
                let scale = StripScale(
                    Pose.resting(.hours(.month), on: day).with(.week, Double(week))
                )
                let frame = FramePicture(scale: scale).frame.frame
                let sides = [frame?.left ?? 0, frame?.right ?? 0]
                let rooms = names(scale).compactMap(\.label?.room)
                #expect(rooms.count >= 2 && sides[0] < sides[1])
                #expect(
                    rooms.allSatisfy { room in
                        sides.allSatisfy { $0 < room.left || room.right < $0 }
                    }
                )
            }
        }
    }

    @Test(arguments: [Pose.Part.zoom, .month])
    func `the names make way for the frame evenly`(part: Pose.Part) {
        for month in months {
            let pose = Pose.resting(
                .hours(.month),
                on: Weeks.thursday(of: Weeks.first(in: month)),
            )
            // Back to a few weeks, or on to the next month.
            let goal = part == .zoom ? 0 : pose.month + 1
            let ways = (0...100)
                .map { step in
                    let value = pose[part].mixed(with: goal, Double(step) / 100)
                    return labels(StripScale(pose.with(part, value)))
                }
            for (labels, next) in zip(ways, ways.dropFirst()) {
                for label in labels {
                    let other = next.first { $0.id == label.id } ?? label
                    let left = [label, other].compactMap(\.name.label?.room.left)
                    #expect(abs(left[1] - left[0]) < 3)
                }
            }
        }
    }

    @Test
    func `a name keeps its number while it goes, moves and changes its form`() {
        let october = Months.number(of: today.month)
        let poses = [
            Pose.resting(), .resting(.hours(.month)), .resting(.hours(.year)),
            Pose.resting().with(.week, 1_345.3).with(.zoom, 0.5),
        ]
        for pose in poses {
            let labels = labels(StripScale(pose))
            #expect(Set(labels.map(\.id)).count == labels.count)
            let name = labels.first { $0.id == october }?.name
            #expect(name?.label?.texts.first?.hasPrefix("Oct") == true)
        }
    }

    /// Three letters take up to 26 points.
    @Test(arguments: [375.0, 390, 393, 402, 420, 430, 440])
    func `in a year every month has a name, all of them in the same form`(width: Double) {
        for number in 2_026...2_036 {
            let scale = year(number, width: width)
            let labels = names(scale).compactMap(\.label)
            let forms = width > 400 ? [["Jan", "J"], ["Feb", "F"]] : [["J"], ["F"]]
            #expect(labels.count == 12 && labels.map(\.texts).prefix(2) == forms[...])
            #expect(labels.allSatisfy { $0.room.width > (width > 400 ? 28 : 24) })
            #expect(labels.allSatisfy { abs(($0.room.top + $0.room.bottom) / 2 - 603.3) < 1e-9 })
            for (index, label) in labels.enumerated() {
                // The name stands below the columns of its month.
                let first = Weeks.first(in: Period(.month, containing: Day(1, index + 1, number)))
                let next = Weeks.first(
                    in: Period(.month, containing: Day(1, index + 1, number)).advanced(by: 1)
                )
                let middle = (scale.middle(of: first) + scale.middle(of: next - 1)) / 2
                #expect(abs(label.room.middle - middle) < scale.width)
            }
        }
    }

    @Test
    func `in a year the hours or the rate of each month stand above its name`() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(9, 10, 2_026))
        func figures(_ pose: Pose) -> [Mark] {
            labels(StripScale(pose), scenario.facts).compactMap(\.figure)
        }
        let year = Pose.resting(.hours(.year))
        let marks = figures(year)
        let texts = marks.compactMap(\.label?.texts.first)
        #expect(texts == Array(repeating: "–", count: 8) + ["166", "51", "–", "–"])
        #expect(marks.map(\.tone).firstIndex(of: .ink) == 9)
        #expect(marks[9].label?.style == Design.Label.read && marks[8].tone == .soft)
        let rooms = marks.compactMap(\.label?.room)
        #expect(rooms.allSatisfy { abs(($0.top + $0.bottom) / 2 + 4.7 - 590) < 1e-9 })
        #expect(rooms.map(\.left) == names(StripScale(year)).compactMap(\.label?.room.left))
        // The figure of the one is never pale beside that of the other.
        let days = [0.49, 0.51, 1].map { figures(year.with(.share, $0))[8].label?.texts.first }
        #expect(days == ["166", "64", "64"])
        #expect(figures(.resting(.hours(.month))).isEmpty)
    }

    @Test
    func `over the days on site the names rise into the space of the hours once these are gone`() {
        func foot(_ pose: Pose) -> Double {
            (names(StripScale(pose)).first?.label?.room.level ?? 0) + 4.7 - 570
        }
        let month = Pose.resting(.hours(.month))
        let feet = [0, 0.4, 0.7, 1].map { foot(month.with(.share, $0)) }
        #expect(feet.map { ($0 * 10).rounded() / 10 } == [39, 39, 31.5, 24])
        #expect(abs(foot(.resting(.attendance(.week))) - 39) < 1e-9)
    }

    @Test
    func `the names of the months fade and never stand twice while a year comes on show`() {
        var opacities = [1.0]
        for step in 0...100 {
            let pose = Pose.resting(.hours(.month)).with(.zoom, 1 + Double(step) / 25)
            let seen = names(StripScale(pose))
            #expect(Set(seen.compactMap(\.label?.side)).count <= 1)
            let opacity = seen.first?.opacity ?? 0
            #expect(seen.allSatisfy { $0.opacity == opacity })
            #expect(abs(opacity - (opacities.last ?? 0)) < 0.04)
            opacities.append(opacity)
        }
        #expect(opacities.min() == 0 && opacities.last == 1)
    }
}

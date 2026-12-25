import HoursCore
import Testing

@testable import HoursScreen

struct MonthLabelsTests {
    private let today = Day(14, 10, 2_026)
    private let texts = StripTexts(.none(on: Day(14, 10, 2_026)), .british)

    /// The month of today and the 47 before it.
    private var months: [Period] {
        let number = Months.number(of: today.month)
        return (number - 47...number).map(Months.month)
    }

    /// Returns the months that are seen, with what is known of them.
    private func labels(_ scale: StripScale, _ facts: Facts? = nil) -> [MonthLabel] {
        let known = facts.map { StripTexts($0, .british) } ?? texts
        return MonthLabels(scale: scale, texts: known).labels()
    }

    /// Returns the names that are seen.
    private func names(_ scale: StripScale) -> [Mark] { labels(scale).map(\.name) }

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
        #expect(labels.allSatisfy { abs($0.foot - 609) < 1e-9 })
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
        for month in months.suffix(24) {
            // The month begins or ends where the line of the next one lies on the screen.
            let last = Weeks.first(in: month.advanced(by: 1)) - 1
            let pose = Pose.resting(.hours(.month), on: Weeks.thursday(of: last))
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

    @Test
    func `over the days on site the names rise into the space of the hours once these are gone`() {
        func foot(_ pose: Pose) -> Double {
            (names(StripScale(pose)).first?.label?.foot ?? 0) - 570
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
            // Those of the year come when the others have gone, both on half of the way.
            #expect(abs(opacity - abs(1 - 2 * pose.year)) < 1e-9)
            opacities.append(opacity)
        }
        #expect(opacities.min() == 0 && opacities.last == 1)
    }
}

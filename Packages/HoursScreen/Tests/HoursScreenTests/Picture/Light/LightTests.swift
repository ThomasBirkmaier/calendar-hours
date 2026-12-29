import HoursCore
import Testing

@testable import HoursScreen

/// What of the picture steps back in a light, and what stays.
struct LightTests {
    /// A light in which each part of the picture has another level.
    private static let uneven = Light(
        levels: Dictionary(
            uniqueKeysWithValues: Light.Part.allCases.enumerated()
                .map { ($1, 0.2 + 0.05 * Double($0)) }
        ),
        daysOff: [:],
    )

    /// Two weeks of ordinary days, with a day of vacation in this one.
    private var invented: Scenario {
        get throws {
            var scenario = Scenario()
            try scenario.setTarget(40)
            scenario.addOrdinaryDays(Day(5, 10, 2_026)...Day(15, 10, 2_026))
            scenario.addAllDay("Hiking", on: Day(16, 10, 2_026)...Day(16, 10, 2_026))
            return scenario
        }
    }

    /// Returns how much of each mark is left, without those of which nothing is seen.
    private func parts(_ marks: [Mark], of others: [Mark]) -> [(mark: Mark, part: Double)] {
        zip(marks, others).map { ($1, $0.opacity / $1.opacity) }
    }

    @Test
    func `on the strip days, targets and dates step back by themselves, and lines never`() throws {
        let (picture, scale) = (try invented.picture, Room.window(1_120).scale(.hours(.year)))
        let marks = picture.marks(on: scale)
        let lit = picture.lit(by: Self.uneven).marks(on: scale)
        #expect(lit.count == marks.count)
        for (mark, part) in parts(lit, of: marks) {
            let level: Double =
                switch mark.tone {
                case .site, .siteAway: Self.uneven[.site]
                case .home, .homeAway: Self.uneven[.home]
                case .soft, .ink: Self.uneven[mark.label == nil ? .target : .scale]
                default: 1
                }
            #expect(abs(part - level) < 1e-9, "\(mark)")
        }
        let tones = Set(marks.map(\.tone))
        #expect(tones.isSuperset(of: [.siteAway, .homeAway, .soft, .open, .edge]))
    }

    @Test(arguments: [Place.Open.hours(.year), .attendance(.year)])
    func `the names of the months and their figures step back, and the cursor does not`(
        open: Place.Open
    ) throws {
        let (picture, scale) = (try invented.picture, Room.window(1_120).scale(open))
        let (runner, lit) = (
            picture.runner(on: scale), picture.lit(by: Self.uneven).runner(on: scale),
        )
        #expect(lit.cursor == runner.cursor && lit.months.count == 12)
        #expect(lit.marks != runner.marks)
        let figure: Light.Part = open == .hours(.year) ? .hours : .rateOfMonth
        #expect(runner.months.contains { $0.figure != nil })
        for (month, other) in zip(lit.months, runner.months) {
            #expect(month.name == other.name.faded(to: Self.uneven[.scale]))
            #expect(month.figure == other.figure?.faded(to: Self.uneven[figure]))
        }
    }

    /// Returns how much a light leaves of the marks above the strip of a window that are meant.
    private func levels(
        _ room: Room
    ) throws -> ((Mark) -> Bool) -> [Light.Part?] {
        let pose = Pose.resting(in: room.arrangement)
        let picture = WeekPicture(above: try invented.picture)
        let draw = { (picture: WeekPicture) in
            picture.drawing(pose, in: room, nil, width: Ruler.width(of:_:))
        }
        let (drawing, lit) = (draw(picture), draw(picture.lit(by: Self.uneven)))
        #expect(lit.rows == drawing.rows && lit.marks.count == drawing.marks.count)
        let parts = parts(lit.marks, of: drawing.marks)
        return { isMeant in
            let found = parts.filter { isMeant($0.mark) }
                .map { _, level in
                    Light.Part.allCases.first { abs(Self.uneven[$0] - level) < 1e-9 }
                }
            return Array(Set(found))
        }
    }

    @Test
    func `above the strip each mark of the days steps back with what it is about`() throws {
        let levels = try levels(.window(1_120))
        #expect(levels { [.open, .edge, .line].contains($0.tone) } == [nil])
        #expect(levels { $0.tone == .home } == [.home])
        #expect(levels { $0.tone == .site && $0.line.isEmpty } == [.site])
        #expect(levels { $0.tone == .site && !$0.line.isEmpty } == [.commute])
        #expect(levels { $0.dot != nil || $0.label?.texts == ["Hiking"] } == [.daysOff])
        #expect(levels { $0.label?.texts == ["08:00"] } == [.scale])
    }

    @Test
    func `the line of a week steps back up to its target, and the line below today does not`()
        throws
    {
        let levels = try levels(.window(440))
        #expect(levels { $0.tone == .now } == [nil])
        #expect(levels { $0.tone == .rail || $0.tone == .ink && !$0.line.isEmpty } == [.target])
        #expect(levels { $0.tone == .siteText } == [.site])
        #expect(levels { $0.dot != nil } == [.daysOff])
    }

    @Test
    func `in the full light everything is as it is`() throws {
        let (picture, scale) = (try invented.picture, Room.window(1_120).scale(.hours(.year)))
        #expect(picture.lit(by: .full).marks(on: scale) == picture.marks(on: scale))
        #expect(Light(levels: [.hours: 1], daysOff: [.vacation: 0]) == .full)
    }
}

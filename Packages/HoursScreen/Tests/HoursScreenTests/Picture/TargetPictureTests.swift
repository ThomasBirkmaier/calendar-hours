import Testing

@testable import HoursScreen

struct TargetPictureTests {
    private static let columns = [36.0, 36, 28.8, 0, nil]
        .enumerated()
        .reduce(into: [Int: WeekColumn]()) { $0[$1.offset] = .of([], target: $1.element) }

    /// Draws the line over a week, with week 1 in the middle and 3.7 points for each hour.
    private func marks(
        _ week: Int,
        zoom: Double = 0,
        share: Double = 0,
        onSite: Double = 1,
    ) -> [Mark] {
        let pose = Pose(
            week: 1,
            zoom: zoom,
            share: share,
            onSite: onSite,
            hours: 202 / 3.7 - 2.4,
            firstWeek: 0,
            lastWeek: 52,
        )
        let scale = StripScale(pose)
        let weeks = ChangingWeeks(now: Self.columns, past: [:], part: 1, lastPart: 1)
        return TargetPicture(columns: weeks, scale: scale).marks(of: week)
    }

    @Test
    func `the line stands over the whole week and leaves the days that it crosses open`() {
        let marks = marks(1)
        #expect(marks.map(\.tone) == [.open, .ink])
        #expect(marks.compactMap(\.weight) == [Design.Target.air, Design.Line.target])
        for mark in marks {
            #expect(mark.line.map { $0.left.rounded() } == [192, 248] && mark.opacity == 1)
            #expect(mark.line.allSatisfy { abs($0.top - 570 + 36 * 3.7) < 1e-6 })
        }
    }

    @Test
    func `a fine step leads to a week with another target, but not to one without`() {
        let step = marks(2).last
        #expect(step?.weight == Design.Line.hair && step?.tone == .ink)
        #expect(step?.line.map { $0.left.rounded() } == [248, 248])
        #expect(step?.line.map { ((570 - $0.top) / 3.7 * 10).rounded() / 10 } == [36, 28.8])
        #expect(marks(4).isEmpty && marks(5).isEmpty)
    }

    @Test
    func `a step fades with the target of the week from which it leads`() {
        var columns = Self.columns
        columns[1]?.targetPart = 0.25
        let weeks = ChangingWeeks(now: columns, past: [:], part: 1, lastPart: 1)
        let picture = TargetPicture(columns: weeks, scale: StripScale(Pose(week: 1)))
        #expect(picture.marks(of: 2).map(\.opacity) == [1, 1, 0.25])
        #expect(picture.marks(of: 1).map(\.opacity) == [0.25, 0.25])
    }

    @Test
    func `a target of no hours stands clear of the line of the columns`() {
        #expect(marks(3)[1].line.map(\.top) == [569, 569])
    }

    @Test
    func `in a year the line is grey, has no steps and leaves out the weeks without a target`() {
        let year = [1, 2, 3].map { marks($0, zoom: 5).filter { $0.opacity > 0 } }
        #expect(year.map { $0.map(\.tone) } == [[.soft], [.soft], []])
        let half = marks(2, zoom: 3)
        #expect(half.map(\.opacity) == [0.5, 1, 0.5])
        #expect(half[1].blend == Mark.Blend(tone: .soft, part: 0.5))
    }

    @Test
    func `without days on site the line cuts no day and is dark in a year as well`() {
        for zoom in [0.0, 1, 3, 5] {
            let seen = marks(1, zoom: zoom, onSite: 0).filter { $0.opacity > 0 }
            #expect(seen.map(\.tone) == [.ink] && seen[0].blend == nil && seen[0].opacity == 1)
        }
        let way = marks(1, zoom: 3, onSite: 0.5)
        #expect(way.map(\.opacity) == [0.25, 1])
        #expect(way[1].blend == Mark.Blend(tone: .soft, part: 0.25))
    }

    @Test
    func `in a year a line comes evenly with its first hours, as after another reading`() {
        let opacities = [0, 0.125, 0.25, 0.5, 8]
            .map { hours in
                let weeks = ChangingWeeks(
                    now: [1: WeekColumn.of([], target: hours)],
                    past: [:],
                    part: 1,
                    lastPart: 1,
                )
                let scale = StripScale(Pose(week: 1, zoom: 5, firstWeek: 0, lastWeek: 52))
                return TargetPicture(columns: weeks, scale: scale).marks(of: 1)[1].opacity
            }
        #expect(opacities == [0, 0.25, 0.5, 1, 1])
    }

    @Test
    func `the line goes early on the way into days`() {
        let opacities = [0.0, 0.225, 0.44].map { marks(1, share: $0).last?.opacity ?? 0 }
        #expect(zip(opacities, [1, 0.5, 0.02]).allSatisfy { abs($0 - $1) < 0.01 })
        #expect(marks(1, share: 0.45).isEmpty && marks(1, share: 1).isEmpty)
    }
}

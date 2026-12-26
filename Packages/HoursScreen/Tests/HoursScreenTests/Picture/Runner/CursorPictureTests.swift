import HoursCore
import Testing

@testable import HoursScreen

struct CursorPictureTests {
    private static let present = Weeks.number(of: Day(14, 10, 2_026))
    /// Where a line of one point has its middle when it lies on whole pixels next to the cursor.
    private static let middle = 220 + 1.0 / 6
    /// From the present week on: 36 hours to work, 18, none and no target at all.
    ///
    /// The target of the last week stands 5 points above the line of the columns.
    private static let columns = [36.0, 18, 0, nil, 5 / 3.7].enumerated()
        .reduce(into: [Int: WeekColumn]()) { columns, target in
            columns[present + target.offset] = .of([], target: target.element)
        }

    /// Draws the cursor some weeks after the present one, with 3.7 points for each hour.
    private func cursor(_ open: Place.Open? = nil, after weeks: Double = 0) -> CursorPicture {
        var pose = Pose.resting(open).with(.hours, 202 / 3.7 - 2.4)
        pose.week += weeks
        return cursor(over: Self.columns, on: StripScale(pose))
    }

    /// Draws the cursor over some weeks.
    private func cursor(over columns: [Int: WeekColumn], on scale: StripScale) -> CursorPicture {
        let known = ChangingWeeks(now: columns, past: [:], part: 1, lastPart: 1)
        return CursorPicture(
            target: TargetPicture(columns: known, scale: scale),
            calendar: CalendarPicture(
                weeks: ChangingWeeks(now: [:], past: [:], part: 1, lastPart: 1),
                scale: scale,
            ),
            present: Self.present,
        )
    }

    private func seen(_ cursor: CursorPicture) -> [Mark] { cursor.marks.filter(\.isSeen) }

    private func ring(_ cursor: CursorPicture) -> Mark? { seen(cursor).first { $0.dot != nil } }

    /// Returns the height of a point in hours.
    private func hours(_ top: Double?) -> Double { ((570 - (top ?? 0)) / 3.7 * 10).rounded() / 10 }

    @Test
    func `a hairline leads from its head down to a ring on the target`() {
        let marks = seen(cursor())
        #expect(marks.count == 3 && marks.allSatisfy { $0.opacity == 1 })
        #expect(marks[0].line.map(\.left) == [Self.middle, Self.middle] && marks[0].weight == 1)
        #expect(marks[0].line.first?.top == 350)
        #expect(marks[1].radius == 4 && marks[1].outline == 1.333)
        #expect(marks[1].dot?.left == Self.middle && hours(marks[1].dot?.top) == 36)
        // It ends at the ring and not in it.
        #expect((marks[1].dot?.top ?? 0) - (marks[0].line.last?.top ?? 0) == 4)
        #expect(marks[2].points.map(\.left) == [-4.5, 4.5, 0].map { Self.middle + $0 })
        #expect(marks[2].points.map(\.top) == [350, 350, 355.5])
    }

    @Test
    func `the cursor is red on the present week and nowhere else`() {
        for (weeks, tone) in [(0, Tone.now), (0.49, .now), (0.51, .ink), (2, .ink)] {
            #expect(seen(cursor(after: weeks)).allSatisfy { $0.tone == tone && $0.blend == nil })
        }
    }

    @Test
    func `between two weeks the ring goes evenly from one target to the other`() {
        let levels = [0, 0.35, 0.5, 0.65, 1]
            .map { hours(ring(cursor(after: $0))?.dot?.top) }
        #expect(levels == [36, 36, 27, 18, 18])
        // A week without a target has none, and the hairline ends early.
        let rings = [2.35, 2.5, 2.65].map { ring(cursor(after: $0))?.opacity }
        #expect(rings == [1, 0.5, nil])
        #expect(seen(cursor(after: 3))[0].line.last?.top == 364)
        #expect(ring(cursor(after: -1)) == nil && ring(cursor(after: -0.4)) != nil)
        // It stands at the only target that there is, on both sides of it.
        #expect(
            [-0.6, -0.5, -0.4].map { hours(ring(cursor(after: $0))?.dot?.top) } == [36, 36, 36]
        )
        #expect([2.4, 2.6].map { ring(cursor(after: $0))?.dot?.top.rounded() } == [569, 569])
    }

    @Test(arguments: [Pixels(density: 2), .sharpest])
    func `the ring stands around the middle of the line at the target`(screen: Pixels) {
        let scale = StripScale(.resting().with(.hours, 202 / 3.7 - 2.4), on: screen)
        let weeks = stride(from: 30.0, to: 34, by: 0.13)
            .flatMap { target in
                // The line is thinner above a week that misses its target by a few minutes.
                let days = [0.0, 0.051, 0.1, 0.2, 0.3, 4].map { [(target - $0, DayKind.onSite)] }
                return ([[]] + days).map { WeekColumn.of($0, target: target) }
            }
        for column in weeks {
            let cursor = cursor(over: [Self.present: column], on: scale)
            let week = ColumnPicture(
                column: column,
                number: Self.present,
                scale: scale,
                nearness: Nearness(scale.pose, isOnGlass: true),
            )
            let line = cursor.target.marks(of: Self.present, behind: [.init(week)], seen: 1)
                .first?
                .sharp(on: screen)
            #expect(abs((line?.line[0].top ?? 0) - (ring(cursor)?.dot?.top ?? 1)) < 1e-6)
        }
    }

    @Test
    func `on the days on site no ring stands, and the hairline leaves the dates alone`() {
        for open in [Place.Open.attendance(.week), .attendance(.year)] {
            let cursor = cursor(open)
            #expect(ring(cursor) == nil)
            #expect(seen(cursor).contains { $0.line.last?.top == 355 })
            #expect(cursor.gaps.allSatisfy { !$0.isSeen })
        }
    }

    @Test
    func `in a year the end of the hairline marks the week below the columns`() {
        let end = seen(cursor(.hours(.year))).first
        #expect(end?.line.map(\.top) == [570, 573] && end?.opacity == 1)
        // It does not reach into a ring that stands on the line of the columns.
        #expect(seen(cursor(.hours(.year), after: 2)).count == 3)
        let half = seen(cursor(.hours(.year), after: 4)).first
        #expect(half?.line.last?.top == 573 && half.map { abs($0.opacity - 0.5) < 0.01 } == true)
        #expect(!seen(cursor()).contains { $0.line.last?.top == 573 })
    }

    @Test
    func `the weeks in the glass stay clear of the hairline and the ring`() {
        let gaps = cursor().gaps
        #expect(gaps.allSatisfy { $0.tone == .open && $0.opacity == 1 })
        #expect(gaps[0].weight == 4 && gaps[0].line.map(\.left) == [Self.middle, Self.middle])
        #expect(gaps[1].radius == 6.2 && gaps[1].dot == ring(cursor())?.dot)
        #expect(gaps[0].line.last == gaps[1].dot)
    }
}

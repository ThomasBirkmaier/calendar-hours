import Testing

@testable import HoursScreen

/// The line at the target of a week, with 3.7 points for each hour over columns at 570.
struct TargetPictureTests {
    /// The number of the week that is drawn.
    private static let week = 10

    /// Returns where the weeks lie when this one is some weeks away from the cursor.
    private func scale(
        away: Double = 2,
        zoom: Double = 0,
        share: Double = 0,
        on pixels: Pixels = .sharpest,
    ) -> StripScale {
        let pose = Pose(
            week: Double(Self.week) - away,
            zoom: zoom,
            share: share,
            hours: 202 / 3.7 - 2.4,
            firstWeek: 0,
            lastWeek: 52,
        )
        return StripScale(pose, on: pixels)
    }

    /// Returns the line at the target of a week with some hours, and the space that its days take.
    private func marks(
        _ hours: Double = 20,
        of target: Double? = 36,
        seen: Double = 1,
        on scale: StripScale? = nil,
    ) -> [Mark] {
        let column = WeekColumn.of([(hours, .home)], target: target)
        let weeks = ChangingWeeks(now: [Self.week: column], past: [:], part: 1, lastPart: 1)
        return TargetPicture(columns: weeks, scale: scale ?? self.scale())
            .marks(of: Self.week, seen: seen)
    }

    /// Returns how many pixels of the line are seen above the days.
    private func pixels(_ marks: [Mark], on screen: Pixels = .sharpest) -> Double? {
        let sharp = marks.map { $0.sharp(on: screen) }
        guard let middle = sharp.first?.line.first?.top, let width = sharp.first?.weight,
            let days = sharp.last?.block
        else { return nil }
        return ((days.top - middle + width / 2).clamped(to: 0...width) * screen.density).rounded()
    }

    /// Returns how far the line reaches beyond the days on both sides.
    private func ends(_ marks: [Mark]) -> [Double] {
        guard let line = marks.first?.line, let days = marks.last?.block else { return [] }
        return zip(line, [days.left, days.right]).map { (abs($0.left - $1) * 1_000).rounded() }
    }

    @Test(arguments: [-2.0, 2])
    func `a week below its target has a quiet line above it, as wide as its days`(away: Double) {
        let marks = marks(on: scale(away: away))
        #expect(marks.map(\.tone) == [.soft, .open] && marks.allSatisfy { $0.opacity == 1 })
        #expect(marks[0].blend == nil && marks[0].weight == 1.333)
        #expect(marks[0].line.map { ($0.left - 56 * away).rounded() } == [199, 241])
        #expect(marks[0].line.allSatisfy { abs(570 - $0.top - 36 * 3.7) < 1e-6 })
        #expect(ends(marks) == [0, 0])
    }

    @Test
    func `days hide as much of the line as they reach`() {
        let hours = [0.0, 20, 35, 35.75, 35.9, 36, 36.1, 50]
        #expect(hours.map { pixels(marks($0)) } == [4, 4, 4, 3, 2, 0, 0, 0])
        // Two pixels stay free between the days and what is seen of the line.
        let days = marks(35.75).last?.block
        #expect(days.map { ((570 - 35.75 * 3.7 - $0.top) * 3).rounded() } == 2)
        // Nothing is left of the line at any height once the days reach it.
        for screen in [Pixels(density: 2), .sharpest] {
            let scale = scale(on: screen)
            let targets = stride(from: 1.0, to: 9, by: 0.07)
            #expect(targets.allSatisfy { pixels(marks($0, of: $0, on: scale), on: screen) == 0 })
        }
        // Away from the cursor nothing is left of the line in the round corners of the days.
        #expect(marks(36).last?.corners == Corners(upper: 0, lower: 0))
    }

    @Test
    func `the line of the week that is read is in ink and ends beside its days`() {
        let scale = scale(away: 0)
        let marks = marks(50, on: scale)
        #expect(marks[0].tone == .ink && marks[0].blend == nil)
        #expect(ends(marks) == [2_333, 2_333])
        #expect(marks[1].corners == Corners(upper: scale.columnRadius, lower: 0))
    }

    @Test(arguments: [-1.0, 1])
    func `the line turns to ink as the date does, and its ends come later`(side: Double) {
        let looks = [0.7, 0.5, 0.25, 0.15].map { marks(on: scale(away: side * $0)) }
        #expect(looks.map { $0[0].tone } == [.soft, .soft, .ink, .ink])
        #expect(looks.map { ($0[0].blend?.part ?? 0) }.map { ($0 * 10).rounded() } == [0, 5, 0, 0])
        #expect(looks.map { ends($0)[0] }.map { ($0 / 100).rounded() } == [0, 0, 4, 12])
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [37.2, 29.84])
    func `a week that its figures call reached has no line`(screen: Pixels, target: Double) {
        let shown = (target * 10).rounded() / 10
        for away in [0.0, 2] {
            let scale = scale(away: away, on: screen)
            for minutes in [1.0, 2, 3] {
                let marks = marks(shown - minutes / 60, of: target, on: scale)
                #expect(pixels(marks, on: screen) == 0)
            }
            #expect(pixels(marks(shown - 0.25, of: target, on: scale), on: screen) ?? 0 > 0)
        }
    }

    @Test
    func `the line gets narrow evenly on the way from the days to the bar of a year`() {
        let widths = stride(from: 1.0, through: 5, by: 0.1)
            .map { marks(on: scale(zoom: $0))[0].line.map(\.left) }.map { $0[1] - $0[0] }
        let steps = zip(widths, widths.dropFirst()).map { $0 - $1 }
        #expect(zip(steps, steps.dropFirst()).allSatisfy { abs($0 - $1) < 0.5 })
    }

    @Test
    func `in a year the line lies on the pixels of its bar and has no ends`() {
        for away in [0.0, 1, 7] {
            let scale = scale(away: away, zoom: 5)
            let marks = marks(on: scale).map { $0.sharp(on: .sharpest) }
            let bars = ColumnPicture(
                column: .of([(20, .home)]),
                number: Self.week,
                scale: scale,
                nearness: Nearness(scale.pose, isOnGlass: false),
            )
            .barMarks().map { $0.sharp(on: .sharpest) }
            let bar = bars.first?.block
            #expect(marks[0].line.map(\.left) == [bar?.left, bar?.right])
            #expect(ends(marks) == [0, 0] && marks[1].corners == Corners(upper: 0, lower: 0))
        }
    }

    @Test
    func `a week without a target or without anything to do has no line`() {
        #expect(marks(of: nil).isEmpty && marks(of: 0).isEmpty && marks(0, of: 0).isEmpty)
        // It comes evenly with the first hours, as after another reading.
        let opacities = [0.125, 0.25, 0.5, 8].map { marks(0, of: $0).first?.opacity }
        #expect(opacities == [0.25, 0.5, 1, 1])
    }

    @Test
    func `a line that comes or goes never shines through the days`() {
        #expect(marks(seen: 0.25).map(\.opacity) == [0.25, 1] && marks(seen: 0).isEmpty)
        let ways = [0.0, 0.225, 0.44].map { marks(on: scale(share: $0)).map(\.opacity) }
        #expect(ways.map { $0[1] } == [1, 1, 1])
        #expect(zip(ways, [1, 0.5, 0.02]).allSatisfy { abs($0[0] - $1) < 0.01 })
        #expect(marks(on: scale(share: 0.45)).isEmpty && marks(on: scale(share: 1)).isEmpty)
    }
}

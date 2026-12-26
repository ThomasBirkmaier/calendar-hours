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
        let moment = scale ?? self.scale()
        let picture = picture(of: hours, target, on: moment)
        let weeks = [Self.week: picture.column]
        return TargetPicture(
            columns: ChangingWeeks(now: weeks, past: [:], part: 1, lastPart: 1),
            scale: moment,
        )
        .marks(of: Self.week, behind: [.init(picture)], seen: seen)
    }

    /// Returns the column of a week with some hours.
    private func picture(
        of hours: Double,
        _ target: Double?,
        on scale: StripScale,
    ) -> ColumnPicture {
        ColumnPicture(
            column: .of([(hours, .home)], target: target),
            number: Self.week,
            scale: scale,
            nearness: Nearness(scale.pose, isOnGlass: false),
        )
    }

    /// Returns the days of a week with some hours.
    private func days(of hours: Double, on scale: StripScale) -> [Mark] {
        picture(of: hours, nil, on: scale).marks()
    }

    /// Returns how many pixels of the line are seen above the days.
    private func pixels(_ marks: [Mark], on screen: Pixels = .sharpest) -> Double? {
        let sharp = marks.map { $0.sharp(on: screen) }
        guard let middle = sharp.first?.line.first?.top, let width = sharp.first?.weight,
            let days = sharp.last?.block
        else { return nil }
        return ((days.top - middle + width / 2).clamped(to: 0...width) * screen.density).rounded()
    }

    /// Returns how far the line above a week reaches beyond the days on both sides.
    private func ends(on scale: StripScale) -> [Double] {
        guard let line = marks(on: scale).first?.line, let days = days(of: 20, on: scale)[0].block
        else { return [] }
        return zip(line, [days.left, days.right]).map { (abs($0.left - $1) * 1_000).rounded() }
    }

    @Test(arguments: [-2.0, 2])
    func `a week below its target has a quiet line above it, as wide as its days`(away: Double) {
        let marks = marks(on: scale(away: away))
        #expect(marks.map(\.tone) == [.soft, .open] && marks.allSatisfy { $0.opacity == 1 })
        #expect(marks[0].blend == nil && marks[0].weight == 4.0 / 3)
        #expect(marks[0].line.map { ($0.left - 56 * away).rounded() } == [199, 241])
        #expect(marks[0].line.allSatisfy { abs(570 - $0.top - 36 * 3.7) < 1e-6 })
        #expect(ends(on: scale(away: away)) == [0, 0])
    }

    @Test
    func `days hide as much of the line as they reach`() {
        let hours = [0.0, 20, 35, 35.75, 35.9, 36, 36.1, 50]
        #expect(hours.map { pixels(marks($0)) } == [4, 4, 4, 3, 1, 0, 0, 0])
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
        #expect(ends(on: scale) == [3_000, 3_000])
        // The space is round about the same middle as the corners of the days.
        let clear = Pixels.sharpest.width(Design.Line.target).half
        #expect(marks[1].corners == Corners(upper: scale.columnRadius + clear, lower: 0))
    }

    @Test(arguments: [-1.0, 1])
    func `the line turns to ink as the date does, and its ends come later`(side: Double) {
        let scales = [0.7, 0.5, 0.25, 0.15].map { scale(away: side * $0) }
        let looks = scales.map { marks(on: $0) }
        #expect(looks.map { $0[0].tone } == [.soft, .soft, .ink, .ink])
        #expect(looks.map { ($0[0].blend?.part ?? 0) }.map { ($0 * 10).rounded() } == [0, 5, 0, 0])
        #expect(scales.map { ends(on: $0) }.map(\.first) == [0, 0, 500, 1_500])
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

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.0, 1])
    func `beside days over the target the line keeps clear of them`(screen: Pixels, zoom: Double) {
        let scale = scale(away: 0, zoom: zoom, on: screen)
        for hours in [36.0, 50] {
            let sharp = marks(hours, on: scale).map { $0.sharp(on: screen) }
            let days = days(of: hours, on: scale).map { $0.sharp(on: screen) }.compactMap(\.block)
            let (start, end) = (sharp[0].line[0].left, sharp[0].line[1].left)
            let (space, day) = (sharp[1].block ?? days[0], days[0])
            // A pixel at least stays free, and more than one is seen of each end.
            #expect(day.left - space.left > 0.3 && space.right - day.right > 0.3)
            #expect(space.left - start > 0.9 && end - space.right > 0.9)
        }
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.0, 2])
    func `a line of which less is seen is thinner from end to end`(screen: Pixels, away: Double) {
        let scale = scale(away: away, on: screen)
        let whole = marks(on: scale)[0].sharp(on: screen)
        let widths = [35.6, 35.75, 35.8, 35.9, 35.94]
            .map { hours -> Double in
                let marks = marks(hours, on: scale).map { $0.sharp(on: screen) }
                let (line, width) = (marks[0].line, marks[0].weight ?? 0)
                let days = days(of: hours, on: scale)[0].sharp(on: screen).block
                // Its upper edge stays, and the days take nothing from what is left of it.
                let edge = (whole.line[0].top - (whole.weight ?? 0).half, line[0].top - width.half)
                #expect(abs(edge.0 - edge.1) < 1e-6 && line.map(\.left) == whole.line.map(\.left))
                #expect(marks[1].block?.top ?? 0 > line[0].top + width.half - 1e-6)
                #expect(marks[1].block?.left == days?.left && marks[1].block?.right == days?.right)
                #expect(marks[1].corners == Corners(upper: 0, lower: 0))
                return (width * screen.density).rounded()
            }
        #expect(widths == (screen == .sharpest ? [4, 3, 2, 1, 1] : [3, 2, 1, 1, 1]))
    }

    @Test(arguments: [0.0, 1])
    func `days hide the line also on their way into the grid`(zoom: Double) {
        for share in stride(from: 0.02, to: 0.45, by: 0.02) {
            let scale = scale(away: 0, zoom: zoom, share: share)
            let days = days(of: 35.5, on: scale).compactMap(\.block?.top).min() ?? 0
            let space = marks(35.5, on: scale)[1].block?.top ?? .infinity
            #expect(days < scale.base - 35.5 * 3.7 && abs(days - space - 2.0 / 3) < 1e-6)
        }
    }

    @Test
    func `narrow weeks have shorter ends`() {
        // A month has weeks of 38 points, and full ends come with 40.
        #expect([0, 1, 5.0].map { ends(on: scale(away: 0, zoom: $0))[0] } == [3_000, 2_813, 0])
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
            let bar = days(of: 20, on: scale)[0].sharp(on: .sharpest).block
            #expect(marks[0].line.map(\.left) == [bar?.left, bar?.right])
            #expect(marks[1].block?.left == bar?.left && marks[1].block?.right == bar?.right)
            #expect(marks[1].corners == Corners(upper: 0, lower: 0))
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

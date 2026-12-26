import Testing

@testable import HoursScreen

/// The line at the target of a week whose column gives way to another one, because days on site
/// come into use or go out of it.
struct ChangingTargetTests {
    private static let week = 10
    private static let parts = [0, 0.25, 0.5, 0.75, 1]

    /// Draws the target of 36 hours a part of the way from a column with some hours to another one.
    private func marks(
        from last: Double,
        to next: Double,
        _ part: Double,
        away: Double = 2,
    ) -> [Mark] {
        let before = WeekColumn.of([(last, .home)])
        var now = WeekColumn.of([(next, .onSite)])
        now.isInOrder = true
        let weeks = ChangingWeeks(
            now: [Self.week: now],
            past: [Self.week: .init(first: before, last: before)],
            part: part,
            lastPart: 1,
        )
        let scale = StripScale(Pose(week: Double(Self.week) - away, firstWeek: 0, lastWeek: 52))
        let layers = weeks.layers(of: Self.week)
            .map { column, seen in
                ColumnPicture(
                    column: column,
                    number: Self.week,
                    scale: scale,
                    nearness: Nearness(scale.pose, isOnGlass: false),
                    seen: seen,
                )
            }
        return TargetPicture(columns: weeks, scale: scale)
            .marks(of: Self.week, behind: layers.map(TargetPicture.Layer.init), seen: 1)
    }

    /// Returns how much is seen of the line at its upper edge or a little above its lower one, once
    /// all columns have taken their space from it.
    private func seen(_ marks: [Mark], atFoot: Bool = false) -> Double {
        let lines = marks.filter { $0.weight != nil }
        let edge = lines.compactMap { line in
            line.line.first.map { $0.top - (line.weight ?? 0) / 2 }
        }
        let place = (edge.min() ?? 0) + (atFoot ? Design.Line.target - 0.1 : 0.1)
        return marks.reduce(0) { seen, mark in
            if let top = mark.line.first?.top, let width = mark.weight {
                return abs(top - place) < width / 2 ? 1 - (1 - seen) * (1 - mark.opacity) : seen
            }
            return mark.block?.top ?? .infinity < place ? seen * (1 - mark.opacity) : seen
        }
    }

    @Test
    func `the line goes as the column comes that reaches the target, and comes as it goes`() {
        #expect(Self.parts.map { seen(marks(from: 30, to: 38, $0)) } == [1, 0.5, 0, 0, 0])
        #expect(Self.parts.map { seen(marks(from: 38, to: 30, $0)) } == [0, 0, 0, 0.5, 1])
    }

    @Test
    func `the line does not change where both columns are alike`() {
        #expect(Self.parts.map { seen(marks(from: 30, to: 32, $0)) } == [1, 1, 1, 1, 1])
        #expect(Self.parts.map { seen(marks(from: 37, to: 45, $0)) } == [0, 0, 0, 0, 0])
    }

    @Test
    func `a line gets thinner as evenly before a column that nearly reaches the target`() {
        let feet = Self.parts.map { seen(marks(from: 30, to: 35.8, $0), atFoot: true) }
        #expect(feet == [1, 0.5, 0, 0, 0])
        #expect(Self.parts.map { seen(marks(from: 30, to: 35.8, $0)) } == [1, 1, 1, 1, 1])
    }

    @Test
    func `the ends of the week that is read stay beside both columns`() {
        for part in Self.parts {
            let marks = marks(from: 37, to: 45, part, away: 0)
            let (lines, spaces) = (marks.filter { $0.weight != nil }, marks.compactMap(\.block))
            #expect(lines.contains { $0.opacity == 1 && $0.tone == .ink })
            for line in lines.map(\.line) {
                #expect(spaces.allSatisfy { line[0].left < $0.left && $0.right < line[1].left })
            }
        }
    }
}

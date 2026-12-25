import HoursCore
import Testing

@testable import HoursScreen

/// The columns that lie behind one another while days on site go out of use or come into it.
struct ChangingLayersTests {
    private static let with = WeekColumn.of([(8, .home), (4, .onSite)])
    private static let without = Self.inOrder([(8, .onSite), (6, .onSite)])

    /// Creates a week without days on site.
    private static func inOrder(_ days: [(Double, DayKind?)]) -> WeekColumn {
        var column = WeekColumn.of(days)
        column.isInOrder = true
        return column
    }

    /// Returns the layers of a week on its way from two readings to another one, or to none.
    private func layers(
        from first: WeekColumn,
        _ last: WeekColumn,
        to now: WeekColumn?,
        _ part: Double,
        _ lastPart: Double = 1,
    ) -> [ChangingWeeks<WeekColumn>.Layer] {
        ChangingWeeks(
            now: now.map { [1: $0] } ?? [:],
            past: [1: .init(first: first, last: last)],
            part: part,
            lastPart: lastPart,
        )
        .layers(of: 1)
    }

    @Test
    func `a week that has not been read before grows and does not fade over another one`() {
        let column = Self.inOrder([(8, .onSite), (4, .onSite)])
        let past = ChangingWeeks<WeekColumn>(now: [:], past: [:], part: 1, lastPart: 1)
            .past(before: [1: column])
        let layers = ChangingWeeks(now: [1: column], past: past, part: 0.5, lastPart: 1)
            .layers(of: 1)
        #expect(layers.map(\.seen) == [1])
        #expect(layers.first?.column.days.map(\.hours) == [4, 2])
    }

    @Test
    func `while days on site go out of use the new column covers the last one`() {
        let (last, now) = (Self.with, Self.without)
        let steps = [0, 0.25, 0.5, 0.75, 1].map { layers(from: last, last, to: now, $0) }
        #expect(steps.map { $0.map(\.seen) } == [[1, 0], [1, 0.5], [1, 1], [0.5, 1], [1]])
        #expect(steps.dropLast().allSatisfy { $0.map(\.column) == [last, now] })
        #expect(steps.last?.map(\.column) == [now])
    }

    @Test
    func `when they come back on the way, what is seen goes on from there`() {
        let back = { (part: Double, lastPart: Double) in
            layers(from: Self.with, Self.without, to: Self.with, part, lastPart)
        }
        #expect(back(0, 0.25).map(\.seen) == [1, 0.5, 0])
        #expect(back(0.5, 0.25).map(\.seen) == [1, 0.5, 1])
        #expect(back(0.25, 1).map(\.column) == [Self.without, Self.with])
        #expect(back(0.25, 0.25).map(\.column) == [Self.with, Self.without, Self.with])
        #expect(back(1, 0.25).map(\.seen) == [1])
    }

    @Test
    func `another reading of the same kind changes the columns evenly, as ever`() {
        let longer = WeekColumn.of([(8, .home), (8, .onSite)])
        let usual = [1: ChangingWeeks<WeekColumn>.Past(first: Self.with, last: Self.with)]
        let weeks = ChangingWeeks(now: [1: longer], past: usual, part: 0.5, lastPart: 1)
        #expect(weeks.layers(of: 1).map(\.column) == [weeks[1]])
        #expect(weeks.layers(of: 2).isEmpty)
    }

    @Test(arguments: [(with, without), (without, with)])
    func `when the work calendar goes missing on the way, both columns sink into their line`(
        last: WeekColumn,
        next: WeekColumn,
    ) {
        #expect(layers(from: last, next, to: nil, 0, 0.25).map(\.column) == [last, next])
        let half = layers(from: last, next, to: nil, 0.5, 0.75)
        #expect(half.map(\.seen) == [0.5, 1])
        #expect(half.map(\.column.hours) == [last.hours / 2, next.hours / 2])
        #expect(layers(from: last, next, to: nil, 1, 0.75).isEmpty)
    }
}

import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// Weeks that go from what was known of them to what is known now.
struct ChangingWeeksTests {
    private static let today = Day(14, 10, 2_026)
    private static let week = Weeks.number(of: today)
    private static let before = WeekColumn.of(
        [(8, .home), (4, .onSite), (0, .open)],
        target: 36,
    )
    private static let after = WeekColumn.of(
        [(6, .home), (8, .onSite), (5, .home)],
        target: 30,
    )

    private func picture(_ column: WeekColumn?) -> StripPicture {
        let columns = column.map { [Self.week: $0] } ?? [:]
        return StripPicture(columns, today: Self.today)
    }

    /// Returns a scale in the middle of a change, in a few weeks or in a year.
    private func scale(
        _ renewal: Double,
        after last: Double = 1,
        zoom: Double = 0,
        share: Double = 0,
    ) -> StripScale {
        let pose = Pose.resting().with(.renewal, renewal).with(.lastRenewal, last)
        return StripScale(pose.with(.zoom, zoom).with(.share, share))
    }

    /// Returns the marks of the week and of its target that are seen.
    private func marks(_ picture: StripPicture, on scale: StripScale) -> [Mark] {
        picture.weeks(Self.week...Self.week, on: scale, isOnGlass: true).filter(\.isSeen)
    }

    @Test(arguments: [0.0, 1, 5], [0.0, 1])
    func `a change begins and ends with what is known`(zoom: Double, share: Double) {
        let change = picture(Self.after).replacing(picture(Self.before), on: scale(1))
        let (start, end) = (
            scale(0, zoom: zoom, share: share), scale(1, zoom: zoom, share: share),
        )
        #expect(marks(change, on: end) == marks(picture(Self.after), on: end))
        #expect(marks(change, on: start) == marks(picture(Self.before), on: start))
    }

    @Test
    func `days, bars and the target go evenly to their new heights`() {
        let change = picture(Self.after).replacing(picture(Self.before), on: scale(1))
        let half = change.columns(in: scale(0.5).pose)[Self.week]
        #expect(half?.days.map(\.hours) == [7, 6, 2.5] && half?.target == 33)
        let bars = [0.0, 0.5, 1]
            .map { marks(change, on: scale($0, zoom: 5)).compactMap(\.block?.height) }
        #expect(abs(bars[1][0] - (bars[0][0] + bars[2][0]) / 2) < 1e-6)
    }

    @Test
    func `a day that turns into one on site changes its form and sinks to its place`() {
        let home = WeekColumn.of([(8, .home), (8, .onSite), (8, .home)], target: nil)
        let site = WeekColumn.of([(8, .onSite), (8, .onSite), (8, .home)], target: nil)
        let change = picture(site).replacing(picture(home), on: scale(1))
        let steps = stride(from: 0.0, through: 1, by: 0.05)
            .map { change.columns(in: scale($0).pose)[Self.week] }
        // Monday lies on top at first and then between both others.
        let below = steps.compactMap { column in column.map { $0.hours(below: $0.days[0]) } }
        #expect(below.first == 16 && below.last == 8)
        #expect(zip(below, below.dropFirst()).allSatisfy { $0 > $1 && $0 - $1 < 1 })
        let half = marks(change, on: scale(0.5)).filter { $0.block != nil && $0.opacity < 1 }
        #expect(half.map(\.opacity) == [0.5, 0.5] && half.map(\.tone) == [.site, .home])
        // In a year it is the part of the bar on site that grows.
        let bars = marks(change, on: scale(0.5, zoom: 5)).compactMap(\.block?.height)
        #expect(bars.count == 2 && abs(bars[0] - bars[1]) < 1.01)
    }

    @Test
    func `a target that comes or goes fades where it stands, and so does the ring on it`() {
        let bare = WeekColumn.of([(8, .home)], target: nil)
        let aim = WeekColumn.of([(8, .home)], target: 30)
        for (old, new) in [(bare, aim), (aim, bare)] {
            let change = picture(new).replacing(picture(old), on: scale(1))
            let part = new == aim ? 0.25 : 0.75
            let lines = marks(change, on: scale(0.25)).filter { $0.tone == .ink }
            #expect(lines.map(\.opacity).allSatisfy { $0 == part } && !lines.isEmpty)
            let ring = change.runner(on: scale(0.25)).cursor.first { $0.dot != nil }
            #expect(ring?.opacity == part)
        }
    }

    @Test
    func `a week that has not been read before grows from its line`() {
        let change = picture(Self.after).replacing(picture(nil), on: scale(1))
        #expect(marks(change, on: scale(0)).compactMap(\.block).isEmpty)
        let heights = [0.25, 0.5, 1]
            .map { part in
                marks(change, on: scale(part, zoom: 5)).compactMap(\.block?.height).reduce(0, +)
            }
        #expect(abs(heights[1] - heights[2] / 2) < 1.01 && heights[0] < heights[1])
    }

    @Test
    func `without days on site it also grows and does not fade over another one`() {
        var column = WeekColumn.of([(8, .onSite), (4, .onSite)])
        column.isInOrder = true
        let past = ChangingWeeks<WeekColumn>(now: [:], past: [:], part: 1, lastPart: 1)
            .past(before: [1: column])
        let layers = ChangingWeeks(now: [1: column], past: past, part: 0.5, lastPart: 1)
            .layers(of: 1)
        #expect(layers.map(\.seen) == [1])
        #expect(layers.first?.column.days.map(\.hours) == [4, 2])
    }

    @Test
    func `a week that is not known any more sinks into its line, and its target fades`() {
        let other = StripPicture([Self.week + 9: Self.after], today: Self.today)
        let change = other.replacing(picture(Self.before), on: scale(1))
        #expect(marks(change, on: scale(0)) == marks(picture(Self.before), on: scale(0)))
        let half = change.columns(in: scale(0.5).pose)[Self.week]
        #expect(half?.days.map(\.hours).prefix(3) == [4, 2, 0] && half?.seenTarget == 0.5)
        #expect(marks(change, on: scale(1)).compactMap(\.block).isEmpty)
        // It may come back while it is still seen, and after that nothing is left of it.
        let back = picture(Self.after).replacing(change, on: scale(0.5))
        #expect(back.past[Self.week]?.last.hours == 0)
        let still = back.columns(in: scale(0, after: 0.5).pose)[Self.week]
        #expect(still?.days.map(\.hours) == half?.days.map(\.hours) && still?.seenTarget == 0.5)
        #expect(other.replacing(change, on: scale(1)).past.isEmpty)
    }

    @Test
    func `once a reading does not count any more, nothing of its weeks is left at once`() {
        var scenario = Scenario()
        scenario.add("Focus", on: Self.today, at(8)..<at(12))
        let last = scenario.picture
        let unread = StripPicture(scenario.unread, .british)
        #expect(!last.isEmpty && unread.isEmpty)
        #expect(!unread.replacing(last, on: scale(1)).changes)
        // A missing work calendar only takes the weeks away.
        scenario.removeCalendar(Scenario.work)
        #expect(!scenario.picture.isEmpty && scenario.picture.columns.isEmpty)
        #expect(scenario.picture.replacing(last, on: scale(1)).changes)
    }

    @Test
    func `a second change waits while the first one goes on to its end`() {
        let first = picture(Self.after).replacing(picture(Self.before), on: scale(1))
        let last = WeekColumn.of([(2, .home), (8, .onSite), (5, .home)], target: 30)
        let second = picture(last).replacing(first, on: scale(0.5))
        let hours = { (part: Double, lastPart: Double) in
            second.columns(in: scale(part, after: lastPart).pose)[Self.week]?.days.map(\.hours)
        }
        #expect(hours(0, 0.5) == [7, 6, 2.5] && hours(0, 1) == [6, 8, 5])
        #expect(hours(0.5, 1) == [4, 8, 5] && hours(1, 1) == [2, 8, 5])
        // As long as nobody has seen anything of it, a third one takes its place.
        let third = picture(Self.after).replacing(second, on: scale(0, after: 0.75))
        #expect(third.past[Self.week] == second.past[Self.week])
        // Later it goes on from what is seen of both.
        let late = picture(Self.after).replacing(second, on: scale(0.5, after: 1))
        #expect(late.past[Self.week]?.first == Self.after && late.past[Self.week]?.last == last)
        // Without any change there is nothing to go to.
        #expect(first.replacing(first, on: scale(1)).past.isEmpty)
    }

    @Test
    func `the columns set out with a reading, but on a journey not before the strip arrives`()
        throws
    {
        var journeys = try Journeys()
        let next = journeys.picture(longest: 40)
            .replacing(journeys.picture(longest: 45), on: journeys.screen.scale(at: start))
        var alone = journeys.screen
        alone.fit(next, at: start)
        #expect(alone.pose(at: start).renewal == 0 && alone.pose(at: start + 0.3).renewal > 0.8)
        journeys.change()
        journeys.screen.fit(next, at: start + 0.1)
        let arrival = try #require(journeys.arrival(after: start))
        #expect(journeys.screen.pose(at: arrival - 0.001).renewal == 0)
        #expect(journeys.screen.pose(at: arrival + 0.3).renewal > 0.8)
        // A hand that comes before shows all of it at once.
        journeys.screen.scroll(.touched(0), at: start + 0.2)
        #expect(journeys.screen.pose(at: start + 0.5).renewal > 0.8)
        #expect(journeys.screen.pose(at: start + 9).renewal == 1)
    }

    @Test
    func `at the first start the columns grow behind the settings, otherwise they stand there`() {
        for isOpen in [true, false] {
            var screen = Screen.on(Self.today)
            if isOpen { screen.take(.tap(.settings(nil)), at: start - 1) }
            let first = picture(Self.after).replacing(picture(nil), on: screen.scale(at: start))
            screen.fit(first, at: start)
            #expect(screen.pose(at: start).renewal == (isOpen ? 0 : 1))
            #expect(screen.pose(at: start + 1).renewal > 0.99)
        }
    }

    @Test
    func `while days on site go out of use the new column covers the last one`() {
        let last = WeekColumn.of([(8, .home), (4, .onSite)])
        var now = WeekColumn.of([(8, .onSite), (4, .onSite)])
        now.isInOrder = true
        let past = [1: ChangingWeeks<WeekColumn>.Past(first: last, last: last)]
        let layers = [0, 0.25, 0.5, 0.75, 1]
            .map { ChangingWeeks(now: [1: now], past: past, part: $0, lastPart: 1).layers(of: 1) }
        #expect(layers.map { $0.map(\.seen) } == [[1, 0], [1, 0.5], [1, 1], [0.5, 1], [1]])
        #expect(layers.dropLast().allSatisfy { $0.map(\.column) == [last, now] })
        #expect(layers.last?.map(\.column) == [now])
    }

    @Test
    func `when they come back on the way, what is seen goes on from there`() {
        let with = WeekColumn.of([(8, .home), (4, .onSite)])
        var without = WeekColumn.of([(8, .onSite), (4, .onSite)])
        without.isInOrder = true
        let past = [1: ChangingWeeks<WeekColumn>.Past(first: with, last: without)]
        let layers = { (part: Double, lastPart: Double) in
            ChangingWeeks(now: [1: with], past: past, part: part, lastPart: lastPart).layers(of: 1)
        }
        #expect(layers(0, 0.25).map(\.seen) == [1, 0.5, 0])
        #expect(layers(0.5, 0.25).map(\.seen) == [1, 0.5, 1])
        #expect(layers(0.25, 1).map(\.column) == [without, with])
        #expect(layers(0.25, 0.25).map(\.column) == [with, without, with])
        #expect(layers(1, 0.25).map(\.seen) == [1])
        // Another reading of the same kind changes the columns evenly, as ever.
        let longer = WeekColumn.of([(8, .home), (8, .onSite)])
        let usual = [1: ChangingWeeks<WeekColumn>.Past(first: with, last: with)]
        let weeks = ChangingWeeks(now: [1: longer], past: usual, part: 0.5, lastPart: 1)
        #expect(weeks.layers(of: 1).map(\.column) == [weeks[1]])
        #expect(weeks.layers(of: 2).isEmpty)
    }
}

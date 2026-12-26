import HoursCore
import Testing

@testable import HoursScreen

/// The space of the days of the week that is read, beside which the ends of its line stand.
struct TargetSpaceTests {
    /// The number of the week.
    private static let week = 10

    /// Returns the picture of a week that has reached its target with its days, in the columns or a
    /// part of the way from there to the days on site.
    private func picture(
        of days: [(Double, DayKind?)],
        on screen: Pixels,
        share: Double = 0,
    ) -> ColumnPicture {
        let hours = 202 / 3.7 - 2.4
        let pose = Pose(week: Double(Self.week), share: share, hours: hours, lastWeek: 52)
        return ColumnPicture(
            column: .of(days, target: days.map(\.0).reduce(0, +)),
            number: Self.week,
            scale: StripScale(pose, on: screen),
            nearness: Nearness(pose, isOnGlass: false),
        )
    }

    /// Returns the space that the days of a week take from its line.
    private func space(of picture: ColumnPicture) -> Mark? {
        let weeks = [Self.week: picture.column]
        return TargetPicture(
            columns: ChangingWeeks(now: weeks, past: [:], part: 1, lastPart: 1),
            scale: picture.scale,
        )
        .marks(of: Self.week, behind: [.init(picture)], seen: 1).last
    }

    @Test(arguments: [Pixels(density: 2), .sharpest], [0.5, 1, 1.5, 2, 8])
    func `it is as round as the highest day, also when that is short`(
        screen: Pixels,
        hours: Double,
    ) throws {
        // Days at home stand above those on site, on whatever day of the week they are.
        let picture = picture(of: [(hours, .home), (36 - hours, .onSite)], on: screen)
        let days = picture.marks().map { $0.sharp(on: screen) }
        let top = days.compactMap(\.block?.top).min()
        let day = try #require(days.first { $0.block?.top == top }?.corners)
        let space = try #require(space(of: picture)?.corners)
        let clear = screen.width(screen.width(Design.Line.target).half)
        #expect(abs(space.upper - day.upper - clear) < 1e-6)
    }

    @Test(arguments: [0.5, 1, 1.5])
    func `its corner changes evenly while days pass one another`(hours: Double) {
        let days = Array(repeating: (9.0, DayKind.onSite), count: 4) + [(hours, .home)]
        let corners = stride(from: 0, through: 0.44, by: 0.004)
            .compactMap { space(of: picture(of: days, on: .sharpest, share: $0))?.corners?.upper }
        let steps = zip(corners, corners.dropFirst()).map { abs($1 - $0) }
        #expect(corners.count == 111 && steps.allSatisfy { $0 < 0.7 })
    }
}

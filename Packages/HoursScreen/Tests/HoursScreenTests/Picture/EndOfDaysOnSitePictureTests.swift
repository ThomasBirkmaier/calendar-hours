import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the days of a week leave their grid when days on site end while a rate is open.
struct EndOfDaysOnSitePictureTests {
    /// In a year a day at home is lower than a day on site, so there the days change their height.
    private static let rates = [Period.Unit.week, .month].map { Place.Open.attendance($0) }

    private var scenario = Scenario()

    /// Creates a week with nothing on Monday, days on site on Tuesday and Wednesday, a day off on
    /// Thursday and work on Friday and Saturday.
    init() {
        scenario.addOrdinaryDays(Day(13, 10, 2_026)...Day(14, 10, 2_026))
        scenario.addAllDay("Hiking", on: Day(15, 10, 2_026)...Day(15, 10, 2_026))
        for day in [Day(16, 10, 2_026), Day(17, 10, 2_026)] {
            scenario.add("Project", on: day, at(9)..<at(14))
        }
    }

    /// Returns the marks of the week of today, which is read, on a screen.
    private func marks(on screen: Screen, at moment: Date) throws -> [Mark] {
        let week = Period(.week, containing: scenario.today)
        let scale = screen.scale(at: moment)
        let picture = ColumnPicture(
            column: try #require(WeekColumn(week, scenario.facts)),
            number: Weeks.number(of: scenario.today),
            scale: scale,
            nearness: Nearness(scale.pose, isOnGlass: true),
        )
        return picture.marks()
    }

    /// Takes the last commute title away.
    private mutating func end(on screen: inout Screen, at moment: Date) {
        scenario.select("Commute", in: .commute, isSelected: false)
        screen.follow(scenario.facts, at: moment)
    }

    /// Returns where the marks that are seen lie, how large they are and how much of them is seen.
    private func looks(of marks: [Mark]) -> Set<[Double]> {
        let looks = marks.filter { $0.opacity > 0 }
            .map { mark in
                let place = [mark.block?.level ?? mark.dot?.top, mark.block?.height ?? mark.radius]
                return place.compactMap(\.self) + [mark.opacity]
            }
        return Set(looks.map { $0.map { ($0 * 100).rounded() } })
    }

    @Test(arguments: rates)
    mutating func `in the first frame every day still stands where it stood`(open: Place.Open)
        throws
    {
        var screen = scenario.screen(open)
        let rest = screen.restsFrom(at: start)
        let before = try marks(on: screen, at: rest)
        #expect(before.count { $0.block != nil && $0.opacity == 1 } == 3)
        #expect(before.count { $0.dot != nil && $0.opacity == 1 } == 2)
        end(on: &screen, at: rest)
        #expect(looks(of: try marks(on: screen, at: rest)) == looks(of: before))
    }

    @Test(arguments: rates)
    mutating func `the days with work glide and never fade, and everything else fades evenly`(
        open: Place.Open
    ) throws {
        var screen = scenario.screen(open)
        let rest = screen.restsFrom(at: start)
        end(on: &screen, at: rest)
        let time = screen.restsFrom(at: rest).timeIntervalSince(rest)
        let frames = try stride(from: 0, through: time + frame, by: frame)
            .map { try marks(on: screen, at: rest + $0) }
        for (one, next) in zip(frames, frames.dropFirst()) {
            #expect(one.count == next.count)
            for (old, new) in zip(one, next) {
                #expect(abs(new.opacity - old.opacity) < 0.1)
                #expect(abs((new.block?.top ?? 0) - (old.block?.top ?? 0)) < 10)
            }
            #expect(next.count { $0.block != nil && $0.opacity == 1 } >= 3)
        }
        #expect(frames.last?.count { $0.block != nil && $0.opacity == 1 } == 4)
        #expect(frames.last?.contains { $0.dot != nil && $0.opacity > 0 } == false)
    }

    @Test
    mutating func `a day off with work keeps its hours in sight`() throws {
        let thursday = Day(15, 10, 2_026)
        scenario.add("Project", on: thursday, at(9)..<at(11))
        scenario.addCommute(on: thursday)
        var screen = scenario.screen(.attendance(.week))
        let rest = screen.restsFrom(at: start)
        let before = try marks(on: screen, at: rest).count { $0.block != nil && $0.opacity == 1 }
        end(on: &screen, at: rest)
        let after = try marks(on: screen, at: rest).count { $0.block != nil && $0.opacity == 1 }
        #expect(before == 4 && after == 4)
    }
}

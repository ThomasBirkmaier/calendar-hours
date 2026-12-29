import HoursCore
import Testing

@testable import HoursScreen

/// The dots above the weeks of a year for the days off that a sentence is about.
struct DaysOffPictureTests {
    private static let ofVacation = Light(levels: [:], daysOff: [.vacation: 1])

    /// A year with a holiday, some days of vacation and a sick day.
    private var invented: Scenario {
        get throws {
            var scenario = Scenario()
            try scenario.setTarget(40)
            scenario.select("Epiphany", in: .holidays)
            scenario.addOrdinaryDays(Day(1, 6, 2_026)...Day(3, 6, 2_026))
            // From Thursday to the Wednesday after it, with a weekend between.
            scenario.addAllDay("Hiking", on: Day(4, 6, 2_026)...Day(10, 6, 2_026))
            let holiday = Day(6, 1, 2_026)
            scenario.addAllDay("Epiphany", on: holiday...holiday, in: Scenario.holidays)
            let sick = Day(7, 1, 2_026)
            scenario.addAllDay("Sick", on: sick...sick, in: Scenario.work)
            return scenario
        }
    }

    /// Returns the dots above the week of a day in a year.
    private func dots(
        _ day: Day,
        _ scenario: Scenario,
        _ light: Light = Self.ofVacation,
        _ open: Place.Open = .hours(.year),
    ) -> [Mark] {
        let scale = Room.window(1_120).scale(open)
        let columns = scenario.picture.columns(in: scale.pose)
        return DaysOffPicture(columns: columns, scale: scale, light: light)
            .marks(of: Weeks.number(of: day))
            .filter(\.isSeen)
    }

    @Test
    func `a day off is a dot in the room between the target of its week and a full one`() throws {
        let scenario = try invented
        let scale = Room.window(1_120).scale(.hours(.year))
        // Three days of work, of which 23.75 h are done, and two days off.
        let first = dots(Day(4, 6, 2_026), scenario)
        #expect(first.map(\.tone) == [.ink, .ink] && first.allSatisfy { $0.opacity == 1 })
        let levels = first.compactMap(\.dot).map { scale.base - $0.top }
        let hours = [28.0, 36].map(scale.height(of:))
        #expect(zip(levels, hours).allSatisfy { abs($0 - $1) < 1e-9 }, "\(levels) \(hours)")
        let week = Weeks.number(of: Day(4, 6, 2_026))
        #expect(first.allSatisfy { $0.dot?.left == scale.middle(of: week) })
        #expect(first.allSatisfy { 2...3.5 ~= $0.radius ?? 0 })
        // The weekend asks for no hours.
        #expect(dots(Day(10, 6, 2_026), scenario).count == 3)
    }

    @Test
    func `only those of the sentence are seen, and each has its place whatever is read`() throws {
        let scenario = try invented
        let day = Day(6, 1, 2_026)
        #expect(dots(day, scenario).isEmpty)
        let seen = [DayOff.Reason.holiday, .sickness]
            .map { reason in
                dots(day, scenario, Light(levels: [:], daysOff: [reason: 0.5]))
            }
        #expect(seen.map(\.count) == [1, 1] && seen.joined().allSatisfy { $0.opacity == 0.5 })
        #expect(seen[0].first?.dot != seen[1].first?.dot)
        let all = Light(levels: [:], daysOff: [.holiday: 1, .sickness: 1])
        #expect(dots(day, scenario, all).compactMap(\.dot) == seen.joined().compactMap(\.dot))
    }

    @Test
    func `there are none above days, without a target and in weeks that nobody has read`() throws {
        let day = Day(4, 6, 2_026)
        #expect(try dots(day, invented, .full).isEmpty)
        #expect(try dots(day, invented, Self.ofVacation, .attendance(.year)).isEmpty)
        #expect(try dots(Day(4, 6, 2_030), invented).isEmpty)
        var plain = Scenario()
        plain.addAllDay("Hiking", on: day...day)
        #expect(dots(day, plain).isEmpty)
    }

    @Test
    func `a day that comes makes room for itself among the others`() throws {
        let before = try invented
        var after = before
        after.addAllDay("Hiking", on: Day(3, 6, 2_026)...Day(3, 6, 2_026))
        after.events.removeAll { $0.calendar != CalendarID(Scenario.vacation) }
        let day = Day(4, 6, 2_026)
        let scale = Room.window(1_120).scale(.hours(.year))
        let picture = after.picture.replacing(before.picture, on: scale)
        let seen = stride(from: 0.0, through: 1, by: 0.05)
            .map { part in
                DaysOffPicture(
                    columns: picture.columns(in: scale.pose.with(.renewal, part)),
                    scale: scale,
                    light: Self.ofVacation,
                )
                .marks(of: Weeks.number(of: day))
            }
        #expect(seen.first?.filter(\.isSeen).count == 2 && seen.last?.count == 3)
        let last = seen.map { $0.last?.dot?.top ?? 0 }
        #expect(zip(last, last.dropFirst()).allSatisfy { abs($0 - $1) < 12 })
    }

    @Test
    func `they lie on the strip beside the glass and in it`() throws {
        let scale = Room.window(1_120).scale(.hours(.year), on: Day(4, 6, 2_026))
        let picture = try invented.picture.lit(by: Self.ofVacation)
        let isDot = { (mark: Mark) in mark.tone == .ink && mark.opacity == 1 }
        let inGlass = picture.runner(on: scale).marks.filter(isDot)
        #expect(inGlass.filter { $0.dot != nil || !$0.points.isEmpty }.count >= 2)
        #expect(picture.marks(on: scale).contains { isDot($0) && $0.dot != nil })
    }
}

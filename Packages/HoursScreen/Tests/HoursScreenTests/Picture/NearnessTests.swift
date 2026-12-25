import HoursCore
import Testing

@testable import HoursScreen

struct NearnessTests {
    /// The weeks of 28 September and of 26 October 2026, the first and the last that touch October.
    private static let first = Weeks.number(of: Day(28, 9, 2_026))
    private static let last = Weeks.number(of: Day(26, 10, 2_026))

    private func nearness(_ pose: Pose, isOnGlass: Bool) -> Nearness {
        Nearness(pose, isOnGlass: isOnGlass)
    }

    @Test
    func `beside the glass the weeks of the month or year that is read stand out a little`() {
        let weeks = Self.first - 1...Self.last + 1
        let week = nearness(.resting(), isOnGlass: false)
        #expect(weeks.map(week.week) == [0, 0, 0, 0, 0, 0, 0])
        let month = nearness(.resting(.hours(.month)), isOnGlass: false)
        #expect(weeks.map(month.week) == [0, 0.7, 0.7, 0.7, 0.7, 0.7, 0])
        let year = nearness(.resting(.hours(.year)), isOnGlass: false)
        #expect(weeks.map(year.week).allSatisfy { $0 == 0.32 })
        #expect(year.week(Self.last - 60) == 0)
    }

    @Test
    func `a month leaves out the days of its weeks that lie beside it, also below the glass`() {
        for isOnGlass in [false, true] {
            let nearness = nearness(.resting(.hours(.month)), isOnGlass: isOnGlass)
            // Thursday, 1 October, and Saturday, 31 October.
            let start = Weekday.allCases.map { nearness.day($0, in: Self.first) > 0 }
            let end = Weekday.allCases.map { nearness.day($0, in: Self.last) > 0 }
            #expect(start == [false, false, false, true, true, true, true])
            #expect(end == [true, true, true, true, true, true, false])
        }
        let week = nearness(.resting(on: Day(1, 10, 2_026)), isOnGlass: true)
        #expect(Weekday.allCases.allSatisfy { week.day($0, in: Self.first) == 1 })
    }

    @Test
    func `below the glass all is in full tone, but in a year only the week at the cursor`() {
        for open in [nil, Place.Open.hours(.month)] {
            let nearness = nearness(.resting(open), isOnGlass: true)
            #expect((Self.first...Self.last).allSatisfy { nearness.week($0) == 1 })
        }
        let pose = Pose.resting(.hours(.year))
        let number = pose.nearestWeek
        let year = [0.0, 0.25]
            .map { way in
                let nearness = nearness(pose.with(.week, pose.week + way), isOnGlass: true)
                return (number - 1...number + 1).map { (nearness.week($0) * 100).rounded() }
            }
        #expect(year == [[32, 100, 32], [32, 75, 32]])
    }

    @Test
    func `without days on site the weeks of the year stay back behind the one that is read`() {
        let year = Pose.resting(.hours(.year)).with(.onSite, 0)
        let weeks = Self.first...Self.last
        #expect(weeks.allSatisfy { nearness(year, isOnGlass: false).week($0) == 0 })
        #expect(nearness(year, isOnGlass: true).week(year.nearestWeek) == 1)
        let month = Pose.resting(.hours(.month)).with(.onSite, 0)
        #expect(weeks.allSatisfy { nearness(month, isOnGlass: false).week($0) == 0.7 })
    }

    @Test
    func `no week of a month stands out while the strip goes straight to a year`() {
        let year = Pose.resting(.hours(.year)).with(.passing, 1)
        let tones = (0...100)
            .map { step in
                let nearness = nearness(year.with(.zoom, Double(step) / 20), isOnGlass: false)
                let days = [Weekday.monday, .friday].map { nearness.day($0, in: Self.first) }
                #expect(days[0] == days[1] && days[1] == nearness.day(.friday, in: Self.last + 9))
                return days[0]
            }
        #expect(tones.first == 0 && tones.last == 0.32)
        #expect(zip(tones, tones.dropFirst()).allSatisfy { $0 <= $1 })
    }

    @Test(arguments: [false, true])
    func `no tone jumps on any way`(isOnGlass: Bool) {
        let from = Pose.resting(.hours(.month))
        for part in [Pose.Part.zoom, .month, .week] {
            let nearness = (0...100)
                .map { step in
                    let way = Double(step) / 100 * (part == .zoom ? 4 : 1)
                    let pose = from.with(part, from[part] + way)
                    return Nearness(pose, isOnGlass: isOnGlass)
                }
            for (one, next) in zip(nearness, nearness.dropFirst()) {
                for number in Self.first - 5...Self.last + 5 {
                    let change = next.day(.friday, in: number) - one.day(.friday, in: number)
                    #expect(abs(change) < 0.4)
                }
            }
        }
    }
}

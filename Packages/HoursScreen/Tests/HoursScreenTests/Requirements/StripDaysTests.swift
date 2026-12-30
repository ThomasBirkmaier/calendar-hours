import HoursCore
import Testing

@testable import HoursScreen

/// The days behind an open attendance rate in the grid of the strip.
struct StripDaysTests {
    /// What stands in the place of a day.
    private enum Look {
        case onSite, home, off, nothing
    }

    private var scenario = Scenario()
    private let february = Month(2, of: 2_027)

    init() {
        scenario.today = Day(20, 1, 2_027)
    }

    /// Returns what stands in the grid from Monday to Friday of the week of a day.
    private func looks(_ open: Place.Open, at day: Day) -> [Look] {
        let scale = scenario.scale(open, at: day)
        let week = Weeks.number(of: day)
        let marks = scenario.picture.weeks(week...week, on: scale, isOnGlass: true, isBent: true)
            .filter { $0.opacity == 1 }
        return Weekday.allCases.prefix(5)
            .map { weekday in
                func isInRow(_ level: Double?) -> Bool {
                    abs((level ?? 0) - scale.level(of: weekday)) < 1
                }
                let block = marks.first { isInRow($0.block?.level) }
                let dot = marks.first { isInRow($0.dot?.top) && $0.radius ?? 0 > 2 }
                guard let block else { return dot == nil ? .nothing : .off }
                return dot != nil ? .nothing : block.outline == nil ? .onSite : .home
            }
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-ch49] [SR-edf58fbbb0eb/AK-vmx6] on site, home and off`() {
        let monday = Day(8, in: february)
        let wednesday = monday.advanced(by: 2)
        scenario.addCommute(on: monday)
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        for day in [1, 3, 4] {
            scenario.add("Project", on: monday.advanced(by: day), at(9)..<at(12))
        }
        let looks = looks(.attendance(.week), at: monday)
        #expect(looks == [.onSite, .home, .off, .home, .home])
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-pz2n] the grid of a month tells its days apart`() {
        for day in [1, 2] { scenario.addCommute(on: Day(day, in: february)) }
        scenario.addAllDay("Hiking", on: Day(3, in: february)...Day(3, in: february))
        for day in [4, 5] {
            scenario.add("Project", on: Day(day, in: february), at(9)..<at(12))
        }
        let looks = looks(.attendance(.month), at: february.first)
        #expect(looks == [.onSite, .onSite, .off, .home, .home])
    }

    @Test
    func `[SR-bd72cb1b3771/AK-jrcz] a day without a record has no place in the grid`() {
        let looks = looks(.attendance(.week), at: scenario.today)
        #expect(looks == Array(repeating: .nothing, count: 5))
    }

    @Test
    mutating func `[SR-bd72cb1b3771/AK-bbfk] a commute on a day off is seen only as on site`() {
        let wednesday = scenario.today
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        #expect(looks(.attendance(.week), at: wednesday)[2] == .off)
        scenario.addCommute(on: wednesday)
        #expect(looks(.attendance(.week), at: wednesday)[2] == .onSite)
    }

    @Test
    mutating func `with a missing calendar each day with hours stays, and none looks empty`() {
        let monday = Day(8, in: february)
        for day in [0, 1, 3] {
            scenario.add("Project", on: monday.advanced(by: day), at(9)..<at(12))
        }
        scenario.addCommute(on: monday)
        let known = looks(.attendance(.week), at: monday)
        #expect(known == [.onSite, .home, .nothing, .home, .nothing])
        scenario.removeCalendar(Scenario.vacation)
        // The commute on Monday is certain, whatever else that day is.
        #expect(looks(.attendance(.week), at: monday) == known)
        let scale = scenario.scale(.attendance(.week), at: monday)
        let picture = scenario.picture
        let marks = picture.marks(on: scale) + picture.runner(on: scale, isBent: false).marks
        #expect(marks.allSatisfy { $0.dot == nil || $0.outline != nil || $0.tone == .open })
        let dates = picture.labels(on: scale).filter { $0.label?.room.top ?? 0 < scale.base }
        #expect(dates.map(\.label?.texts.first).sorted { $0 ?? "" < $1 ?? "" } == ["11", "8", "9"])
    }

    @Test
    mutating func `without a commute calendar the days off keep their dots`() {
        let monday = Day(8, in: february)
        let wednesday = monday.advanced(by: 2)
        for day in [0, 1] {
            scenario.add("Project", on: monday.advanced(by: day), at(9)..<at(12))
        }
        scenario.addCommute(on: monday)
        scenario.addAllDay("Hiking", on: wednesday...wednesday)
        scenario.assign(.commute, to: "Car")
        #expect(
            looks(.attendance(.week), at: monday) == [.onSite, .home, .off, .nothing, .nothing]
        )
    }
}

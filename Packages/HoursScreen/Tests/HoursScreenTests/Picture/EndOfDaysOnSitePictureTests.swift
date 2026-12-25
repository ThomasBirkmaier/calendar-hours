import HoursCore
import Testing

@testable import HoursScreen

/// What is seen of the days while days on site go out of use or come into it.
struct EndOfDaysOnSitePictureTests {
    private static let opens: [Place.Open?] =
        [nil] + Period.Unit.allCases.flatMap { [.hours($0), .attendance($0)] }
    /// All ways that look different above the strip.
    ///
    /// An open month looks like nothing open there, or like the week with its days, and without
    /// days on site only the hours open.
    private static let waysAbove: [(open: Place.Open?, ends: Bool)] =
        [nil, .hours(.week), .hours(.year)].flatMap { [($0, true), ($0, false)] }
        + [(.attendance(.week), true), (.attendance(.year), true)]

    private var scenario = Scenario()

    /// Creates a week with work at home on Monday and Friday, days on site on Tuesday and
    /// Wednesday, a day off with some work and a commute on Thursday, and work on Saturday.
    init() throws {
        try scenario.setTarget(36)
        scenario.addOrdinaryDays(Day(28, 9, 2_026)...Day(14, 10, 2_026))
        let thursday = Day(15, 10, 2_026)
        scenario.addAllDay("Hiking", on: thursday...thursday)
        scenario.add("Project", on: thursday, at(9)..<at(13))
        scenario.addCommute(on: thursday)
        for day in [Day(16, 10, 2_026), Day(17, 10, 2_026)] {
            scenario.add("Project", on: day, at(9)..<at(12))
        }
    }

    private func drawing(_ marks: [Mark]) -> WeekDrawing {
        WeekDrawing(marks: marks, rows: [], note: nil)
    }

    /// Leaves work on every day of the week but Wednesday, which has only a commute.
    private mutating func leaveOnlyCommuteOnWednesday() {
        let wednesday = Day(14, 10, 2_026)
        scenario.events = []
        scenario.addOrdinaryDays(Day(12, 10, 2_026)...Day(13, 10, 2_026))
        scenario.addCommute(on: wednesday)
        scenario.addOrdinaryDays(Day(15, 10, 2_026)...Day(16, 10, 2_026))
    }

    /// Returns the places of the days that are seen, from top to bottom.
    ///
    /// On its way a day is an outline that fills up, in one and the same place.
    private func places(_ days: [Mark]) -> [Box] {
        Set(days.filter { $0.opacity > 0.001 }.compactMap(\.block)).sorted { $0.top < $1.top }
    }

    /// Returns whether something is the line of a way to work.
    private func isWay(_ mark: Mark) -> Bool { mark.tone == .site && !mark.line.isEmpty }

    @Test(arguments: opens, [true, false])
    func `in the first frame every day and every line still stands where it stood`(
        open: Place.Open?,
        ends: Bool,
    ) {
        // Texts and events are at once those of the new reading, in which a commute can be work:
        // then a block covers its line.
        let change = ChangeOfDaysOnSite(open, in: scenario, ends: ends)
        let strips = [true, false]
            .map { isBefore in
                change.strip(after: 0, isBefore: isBefore).filter { $0.isSeen && $0.label == nil }
            }
        #expect(strips[0] == strips[1])
        let weeks = [true, false].map { change.week(after: 0, isBefore: $0).marks }
        let (fewer, more) = ends ? (weeks[0], weeks[1]) : (weeks[1], weeks[0])
        #expect(Set(fewer.filter { $0.label == nil && !isWay($0) }).isSubset(of: more))
        #expect(open == .hours(.week) || Set(fewer) == Set(more))
    }

    @Test(arguments: [0.1, 0.2, 0.3], [true, false])
    func `the days of a grid that has not opened yet stand where they stood`(
        opened: Double,
        ends: Bool,
    ) {
        let open = Place.Open.attendance(.month)
        let change = ChangeOfDaysOnSite(open, in: scenario, ends: ends, opened: opened)
        let strips = [true, false]
            .map { isBefore in
                change.strip(after: 0, isBefore: isBefore).filter { $0.isSeen && $0.label == nil }
            }
        #expect(strips[0] == strips[1])
    }

    @Test(arguments: opens, [true, false])
    func `no day of the strip jumps`(open: Place.Open?, ends: Bool) {
        let change = ChangeOfDaysOnSite(open, in: scenario, ends: ends, density: 60)
        #expect(Seen.jump(from: 0, to: 1) { drawing(change.days(after: $0)) } == nil)
    }

    @Test(arguments: waysAbove)
    func `nothing jumps above the strip`(open: Place.Open?, ends: Bool) {
        let change = ChangeOfDaysOnSite(open, in: scenario, ends: ends, density: 60)
        #expect(Seen.jump(from: 0, to: 1) { change.week(after: $0) } == nil)
    }

    @Test(arguments: [nil, .hours(.month), .hours(.year)] as [Place.Open?])
    mutating func `no day of a column leaves its place, and the outlines fill up`(
        open: Place.Open?
    ) {
        // Commutes that count as work afterwards would change the scale of the strip.
        scenario.events.removeAll { $0.title == EventTitle("Commute") }
        for day in [13, 14] { scenario.add("Commute", on: Day(day, 10, 2_026), at(8)..<at(8)) }
        let change = ChangeOfDaysOnSite(open, in: scenario)
        let (last, next) = (change.days(after: 0), change.days(after: 1))
        #expect(last.contains(where: \.isOutlined) && !next.contains(where: \.isOutlined))
        for part in stride(from: 0.1, to: 1, by: 0.1) {
            for day in change.days(after: part).compactMap(\.block) {
                let places = (last + next).compactMap(\.block)
                #expect(
                    places.contains { abs($0.top - day.top) + abs($0.bottom - day.bottom) < 0.1 }
                )
            }
        }
    }

    @Test(arguments: [.week, .month] as [Period.Unit], [0, 0.02, 0.1])
    func `from an open grid each day goes to its place alone and runs through no other one`(
        unit: Period.Unit,
        building: Double,
    ) {
        let change = ChangeOfDaysOnSite(.attendance(unit), in: scenario, building: building)
        for part in stride(from: 0.0, through: 1, by: 1 / 32) {
            let days = places(change.days(after: part))
            #expect(days.count <= 6 && days.allSatisfy { $0.height > 1 })
            #expect(zip(days, days.dropFirst()).allSatisfy { $0.bottom < $1.top })
        }
    }

    @Test
    mutating func `a day with only a commute, which is work afterwards, goes there once as well`() {
        leaveOnlyCommuteOnWednesday()
        let change = ChangeOfDaysOnSite(.attendance(.month), in: scenario)
        for part in stride(from: 0.0, through: 1, by: 1 / 64) {
            let days = places(change.days(after: part))
            #expect(days.count == 5)
            #expect(zip(days, days.dropFirst()).allSatisfy { $0.bottom < $1.top })
        }
    }

    @Test
    mutating func `a day whose only commute goes in the same moment fades in the grid`() {
        leaveOnlyCommuteOnWednesday()
        let change = ChangeOfDaysOnSite(
            .attendance(.month),
            in: scenario,
            density: 60,
            losesCommutes: true,
        )
        #expect([0.0, 1].map { places(change.days(after: $0)).count } == [5, 4])
        #expect(Seen.jump(from: 0, to: 1) { drawing(change.days(after: $0)) } == nil)
    }

    @Test
    func `the months keep their rates until the days on site have closed`() {
        let change = ChangeOfDaysOnSite(.attendance(.year), in: scenario)
        let figures = stride(from: 0.0, through: 1, by: 0.05)
            .map { part in
                change.strip(after: part).compactMap { $0.label?.texts.first.flatMap(Int.init) }
            }
        #expect(
            figures[0] == [67, 58] && figures.last?.contains(where: figures[0].contains) == false
        )
        #expect(figures.allSatisfy { $0.isEmpty || [figures.first, figures.last].contains($0) })
    }

    @Test
    mutating func `a reading that finds the days on site gone knows no rate of a month`() {
        let last = scenario.picture
        scenario.select("Commute", in: .commute, isSelected: false)
        let open = Pose.resting(.attendance(.year), on: scenario.today)
        let rates = [open, open.with(.onSite, 0)]
            .map { pose in
                let scale = StripScale(pose)
                let months = scenario.picture.replacing(last, on: scale).runner(on: scale).months
                return months.compactMap { $0.figure?.label?.texts.first.flatMap(Int.init) }
            }
        #expect(rates == [[67, 58], []])
    }

    @Test
    func `each date stands once while the grid closes`() {
        let change = ChangeOfDaysOnSite(.attendance(.week), in: scenario)
        for part in [0, 0.04, 0.08] {
            let dates = change.strip(after: part).filter { $0.label?.texts == ["13"] }
            #expect(dates.count == 1)
        }
    }

    @Test
    func `the ways to work come in where they stand, and count as work from the start afterwards`()
    {
        let ways = { (change: ChangeOfDaysOnSite, part: Double) in
            change.week(after: part).marks.filter(isWay)
        }
        let back = ChangeOfDaysOnSite(.hours(.week), in: scenario, ends: false)
        let come = [0.05, 0.2, 1].map { ways(back, $0) }
        #expect(ways(back, 0).allSatisfy { $0.opacity == 0 } && come.map(\.count) == [3, 3, 3])
        #expect(come[0].map(\.line) == come[2].map(\.line))
        #expect(come[0][0].opacity < come[1][0].opacity && come[2][0].opacity == 1)
        #expect(ways(ChangeOfDaysOnSite(.hours(.week), in: scenario), 0).isEmpty)
    }

    @Test(arguments: [true, false])
    mutating func `where the reasons have room for other words, these come after the last ones`(
        ends: Bool
    ) {
        let titles = ["Garden to dig", "Hiking"]
        scenario.events = []
        for (index, title) in titles.enumerated() {
            let day = Day(12 + 3 * index, 10, 2_026)
            scenario.addAllDay(title, on: day...day)
        }
        let change = ChangeOfDaysOnSite(nil, in: scenario, ends: ends)
        let notes = stride(from: 0.0, through: 1, by: 0.01).map { change.week(after: $0).note }
        let lines = notes.map { $0?.line }
        // Beside days on site the first one alone has room, because it reaches below both days.
        let (last, next) = ends ? (1, 0) : (0, 1)
        let words = lines.reduce(into: [Int?]()) { if $0.last != $1 { $0.append($1) } }
        #expect(words == [last, next])
        let opacities = notes.map { $0?.texts.first?.place.opacity ?? 0 }
        #expect(opacities.first == 1 && opacities.last == 1 && (opacities.min() ?? 1) < 0.1)
    }
}

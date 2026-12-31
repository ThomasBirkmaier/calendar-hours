import HoursCore
import Testing

@testable import HoursScreen

/// The hours of one calendar on the strip.
struct CalendarPictureTests {
    private static let training = CalendarID("Training")

    private var scenario = Scenario()
    private var present: Int { Weeks.number(of: scenario.today) }

    /// Creates work with a weekly target, 4.5 hours of training in the present week and 9 in the
    /// one before.
    init() throws {
        scenario.calendars.append("Training")
        scenario.addOrdinaryDays(Day(28, 9, 2_026)...Day(30, 10, 2_026))
        try scenario.setTarget(36)
        scenario.add("Run", on: Day(13, 10, 2_026), at(18)..<at(19, 30), in: "Training")
        scenario.add("Ride", on: Day(17, 10, 2_026), at(9)..<at(12), in: "Training")
        scenario.add("Ride", on: Day(10, 10, 2_026), at(9)..<at(18), in: "Training")
    }

    /// Returns the scale with the calendar open, whose longest week has 9 hours.
    private func scale(_ unit: Period.Unit = .week, at day: Day? = nil) -> StripScale {
        let read = day ?? scenario.today
        let pose = Pose.resting(.other(Self.training, unit), on: read).with(.calendarHours, 9)
        return StripScale(pose, telling: read)
    }

    private func blocks(_ scale: StripScale) -> [Mark] {
        scenario.picture.marks(on: scale).dropLast().filter { $0.block != nil }
    }

    @Test
    func `each week with hours has one block that stands on the line of the columns`() {
        let marks = blocks(scale())
        let boxes = marks.compactMap(\.block)
        #expect(boxes.count == 2 && boxes.allSatisfy { $0.bottom == 570 })
        // The longest week leaves room for the head of the cursor.
        #expect(abs(boxes[0].height - (220 - 14) / 1.45) < 0.4)
        #expect(abs(boxes[1].height - boxes[0].height / 2) < 0.4)
        #expect(boxes.allSatisfy { abs($0.width - 42) < 0.4 })
        #expect(marks.allSatisfy { $0.corners == Corners(upper: 3, lower: 0) })
        #expect(marks.allSatisfy { $0.outline == nil && $0.tone == .siteAway && $0.blend == nil })
        let glass = scenario.picture.runner(on: scale(), isBent: false).marks
        #expect(Set(glass.filter { $0.block != nil }.map(\.tone)) == [.soft])
    }

    @Test
    func `the work, its target and the ring are gone, and come back as the calendar goes`() {
        let picture = scenario.picture
        func marks(_ part: Double) -> [Mark] {
            let scale = StripScale(scale().pose.with(.calendar, part))
            return picture.marks(on: scale) + picture.runner(on: scale, isBent: false).marks
        }
        let work: Set<Tone> = [.home, .homeAway, .site]
        #expect(marks(1).allSatisfy { !work.contains($0.tone) })
        #expect(marks(0).contains { work.contains($0.tone) })
        let half = marks(0.5).filter { work.contains($0.tone) }
        #expect(!half.isEmpty && half.allSatisfy { $0.opacity <= 0.5 })
        #expect(!marks(0.5).contains { $0.outline != nil && $0.dot != nil && $0.opacity > 0.5 })
        for (part, rings) in [(0.0, 1), (1, 0)] {
            let cursor = picture.runner(on: StripScale(scale().pose.with(.calendar, part))).cursor
            #expect(cursor.count { $0.dot != nil } == rings)
        }
    }

    @Test
    func `the hairline of the cursor ends above the block and goes to the next one evenly`() {
        let strip = scenario.picture
        func end(_ weeks: Double) -> Double {
            let scale = StripScale(scale().pose.with(.week, Double(present) + weeks))
            return strip.runner(on: scale).cursor
                .compactMap { $0.line.last?.top }
                .max() ?? 0
        }
        let picture = CalendarPicture(
            weeks: strip.hours(in: scale().pose),
            scale: scale(),
        )
        #expect(abs(570 - end(0) - picture.height(of: present) - 3) < 0.2)
        #expect(abs(570 - end(-1) - picture.height(of: present - 1) - 3) < 0.2)
        // A week without hours has no block, and the hairline ends above the line of the columns.
        #expect(abs(end(1) - 567) < 0.2)
        let ends = (0...200).map { end(Double($0) / 100 - 1) }
        #expect(zip(ends, ends.dropFirst()).allSatisfy { $0 <= $1 + 1e-9 && $1 - $0 < 5 })
    }

    @Test(arguments: [375.0, 402, 440, 1_024])
    mutating func `in a year all blocks are equally wide on the pixels of the screen`(width: Double)
    {
        for week in 1...50 {
            scenario.add(
                "Run",
                on: Day(1, 1, 2_026).advanced(by: week * 7),
                at(18)..<at(20),
                in: "Training",
            )
        }
        let marks = scenario.picture.marks(
            on: StripScale(.resting(.other(Self.training, .year)), width: width)
        )
        let widths = marks.dropLast().compactMap(\.block).map { ($0.width * 3_000).rounded() }
        #expect(widths.count >= 50 && Set(widths).count == 1)
    }

    @Test
    func `the hours stand in place of the dates, and only the read week without any has its date`()
    {
        func texts(_ scale: StripScale) -> [String?] {
            scenario.picture.labels(on: scale).map(\.label?.texts.first)
        }
        #expect(texts(scale()) == ["9", "4.5"])
        let marks = scenario.picture.labels(on: scale())
        #expect(marks.map(\.tone) == [.soft, .ink])
        #expect(marks.map(\.label?.style) == [Design.Label.plain, Design.Label.read])
        #expect(texts(scale(at: Day(22, 10, 2_026))) == ["9", "4.5", "19"])
        // On the way to the next week, this date goes before that of the next one comes.
        let way = scale(at: Day(22, 10, 2_026)).pose
        let dates = [0, 0.25, 0.5, 0.75]
            .map { part in
                let scale = StripScale(way.with(.week, way.week + part))
                let date = scenario.picture.labels(on: scale)
                    .first { !["9", "4.5"].contains($0.label?.texts.first) }
                return date?.opacity ?? 0
            }
        #expect(dates == [1, 0.5, 0, 0.5])
    }

    @Test
    mutating func `in a month only its days count, and in a year each month has its hours`() {
        scenario.add("Ride", on: Day(30, 9, 2_026), at(9)..<at(12), in: "Training")
        scenario.add("Ride", on: Day(1, 10, 2_026), at(9)..<at(11), in: "Training")
        let october = scenario.textsOfWeeks(.other(Self.training, .month), at: scenario.today)
        #expect(october == ["2", "9", "4.5", nil, nil])
        let year = scenario.textsOfMonths(.other(Self.training, .year), at: scenario.today)
        #expect(year == Array(repeating: "–", count: 8) + ["3", "16", "–", "–"])
    }

    @Test
    func `the figures of the work go before those of the calendar come`() {
        let picture = scenario.picture
        for unit in Period.Unit.allCases {
            let pose = scale(unit).pose
            func seen(_ part: Double) -> [String: Double] {
                let scale = StripScale(pose.with(.calendar, part))
                let figures = picture.runner(on: scale).months.compactMap(\.figure)
                let labels = (picture.labels(on: scale) + figures)
                    .map { ($0.label?.texts.first ?? "", $0.opacity) }
                return Dictionary(labels) { max($0, $1) }
            }
            #expect(seen(0).keys != seen(1).keys && seen(0.5).values.allSatisfy { $0 == 0 })
            #expect(seen(0.25).keys == seen(0).keys && seen(0.75).keys == seen(1).keys)
            #expect(seen(0.25).values.max() == 0.5 && seen(0.75).values.max() == 0.5)
        }
    }

    @Test
    func `the present week has its tick while the hours of a calendar stand below the weeks`() {
        func tick(_ part: Double) -> Mark {
            let pose = scale().pose.with(.week, Double(present) - 2).with(.calendar, part)
            return TickPicture(scale: StripScale(pose)).now(present)
        }
        #expect([0, 0.5, 0.51, 1].map { tick($0).opacity } == [0, 0, 1, 1])
        #expect(tick(1).tone == .now)
    }

    @Test
    mutating func `the list has room for the calendars of the year and of a week at its end`() {
        for title in ["Study", "Errands"] {
            scenario.calendars.append(title)
            scenario.add(title, on: Day(30, 12, 2_025), at(9)..<at(12), in: title)
        }
        let sizes = scenario.picture.calendars.sizes
        #expect(sizes.longest[Self.training] == 9 && sizes.longest[CalendarID("Study")] == 3)
        // Two stand beside each other, and the work is the first of them. The last week of 2025
        // also holds the first days of 2026, and there the list names all three calendars.
        let days = [Day(8, 1, 2_026), Day(1, 1, 2_026), Day(18, 12, 2_025)]
        #expect(days.map(sizes.lines) == [1, 2, 2])
        for day in days {
            let named = scenario.home(after: [.tap(.others(.week)), .day(day)]).figures?.others?
                .listed
            #expect(Double(((named?.count ?? 0) + 1) / 2) == sizes.lines(beside: day))
        }
        // Who reads 2025 reads two of them at its end, and a year without any has one line.
        #expect([Day(31, 12, 2_025), Day(14, 10, 2_030)].map(sizes.lines) == [2, 1])
    }

    @Test
    mutating func `a missing work calendar leaves a calendar its hours`() {
        scenario.removeCalendar(Scenario.work)
        #expect(blocks(scale()).count == 2 && !scenario.picture.isEmpty)
        // Then the list has no place for the work either.
        #expect(!scenario.picture.calendars.sizes.hasWork)
    }
}

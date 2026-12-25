import HoursCore
import Testing

@testable import HoursScreen

struct WeekLabelsTests {
    private let present: Int
    private let known: StripTexts

    /// Creates ordinary days from the middle of September to the middle of November, and two hours
    /// on the first of November, a Sunday.
    init() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(14, 9, 2_026)...Day(15, 11, 2_026))
        scenario.add("Project", on: Day(1, 11, 2_026), at(9)..<at(11))
        present = Weeks.number(of: scenario.today)
        known = StripTexts(scenario.facts, .british)
    }

    /// Returns the labels of the weeks that are seen.
    private func labels(_ pose: Pose, width: Double = 440) -> [Mark] {
        let scale = StripScale(pose, width: width)
        return WeekLabels(scale: scale, texts: known, present: present).marks(of: scale.visible)
    }

    private func texts(_ marks: [Mark]) -> [[String]] { marks.compactMap(\.label?.texts) }

    @Test
    func `a date says its month only when that is not the month below it`() {
        #expect(
            texts(labels(.resting())) == [
                ["21"], ["28 Sep", "28"], ["5"], ["12"], ["19"], ["26"], ["2"],
            ]
        )
    }

    @Test
    func `a date stands on its foot in the middle of its week and has all of its width`() {
        let labels = labels(.resting()).compactMap(\.label)
        let rooms = labels.map(\.room)
        #expect(rooms.map { $0.middle.rounded() } == [52, 108, 164, 220, 276, 332, 388])
        #expect(rooms.allSatisfy { abs($0.width - 56) < 1e-9 })
        #expect(labels.allSatisfy { abs($0.foot - 590) < 1e-9 })
    }

    @Test
    func `the week that is read and the present one stand out`() {
        let marks = labels(.resting().with(.week, Double(present) - 2))
        #expect(marks.map(\.tone) == [.soft, .soft, .soft, .ink, .soft, .now, .soft])
        #expect(marks.allSatisfy { $0.blend == nil })
        let isRead = marks.map { $0.label?.style == Design.Label.read }
        #expect(isRead == [false, false, false, true, false, true, false])
    }

    @Test
    func `the date of the present week is red as soon as the cursor has left the week`() {
        func date(_ away: Double, _ zoom: Double = 0) -> Mark? {
            labels(.resting().with(.week, Double(present) + away).with(.zoom, zoom))
                .first { $0.label?.texts == ["12"] }
        }
        #expect([0, 0.49, -0.49].allSatisfy { date($0)?.tone != .now })
        for away in [0.51, -0.51, 0.8, 2] {
            #expect(date(away)?.tone == .now && date(away)?.blend == nil)
            #expect(date(away)?.label?.style == Design.Label.read)
        }
        #expect(date(2, 0.49)?.tone == .now && date(2, 0.51) == nil)
    }

    @Test
    func `a date gets darker evenly as its week comes to the cursor`() {
        let dates = (0...100)
            .map { step -> Double in
                let pose = Pose.resting().with(.week, Double(present) - 2 + Double(step) / 100)
                let mark = labels(pose).first { $0.label?.texts == ["5"] }
                return mark?.tone == .ink ? 1 : mark?.blend?.part ?? 0
            }
        #expect(dates.first == 0 && dates[30] == 0 && dates[70] == 1 && dates.last == 1)
        #expect(zip(dates, dates.dropFirst()).allSatisfy { $0 <= $1 && $1 - $0 < 0.05 })
    }

    @Test
    func `the hours of the weeks take the place of the dates on the way to a month`() {
        func seen(_ zoom: Double) -> (isDate: Bool, opacity: Double) {
            let marks = labels(.resting(.hours(.month)).with(.zoom, zoom))
            let isDate = texts(marks).contains(["28 Sep", "28"])
            return (isDate, marks.map(\.opacity).max() ?? 0)
        }
        #expect(seen(0) == (true, 1) && seen(0.25) == (true, 0.6875))
        #expect(seen(0.75) == (false, 0.6875) && seen(1) == (false, 1))
        let turn = [0.45, 0.49, 0.5, 0.51, 0.55].map { seen($0) }
        #expect(turn.allSatisfy { $0.opacity < 0.16 } && turn[2].opacity == 0)
        #expect(turn.map(\.isDate) == [true, true, false, false, false])
    }

    @Test(arguments: [320.0, 375, 402, 440, 1_024])
    func `no date and no hours change their form on any way`(width: Double) {
        let month = Pose.resting(.hours(.month))
        var rooms: [Bool: Set<Double>] = [:]
        for step in 0...500 {
            let pose = month.with(.zoom, Double(step) / 100)
            for label in labels(pose, width: width).compactMap(\.label) {
                rooms[pose.unit == .week, default: []].insert((label.room.width * 1_000).rounded())
            }
        }
        let scales = [Pose.resting(), month].map { StripScale($0, width: width) }
        // The form that fits is chosen by the room, which is that of the strip at rest.
        #expect(rooms[true] == [(scales[0].width * 1_000).rounded()])
        #expect(rooms[false] == [(scales[1].width * 1_000).rounded()])
    }

    @Test
    func `hours stand below the weeks of the month that is read and nowhere else`() {
        let marks = labels(.resting(.hours(.month)))
        #expect(texts(marks) == [["13.5", "14"]] + Array(repeating: ["37.5", "38"], count: 4))
        #expect(marks.allSatisfy { $0.tone == .ink && $0.label?.style == Design.Label.read })
        #expect(marks.allSatisfy { $0.opacity == 1 && $0.label?.room.width.rounded() == 38 })
        #expect(labels(.resting(.hours(.month), on: Day(9, 12, 2_026))).isEmpty)
    }

    @Test
    func `the hours move with the frame, and a week in two months never has those of both`() {
        let month = Pose.resting(.hours(.month))
        // The week of 26 October has four days in October and the Sunday in November.
        func shared(_ way: Double) -> Mark? {
            let last = Weeks.number(of: Day(26, 10, 2_026))
            let pose = month.with(.month, month.month + way).with(.week, Double(last))
            return labels(pose).first { $0.label?.room.middle == 220 }
        }
        #expect(shared(0)?.label?.texts.first == "37.5" && shared(0)?.opacity == 1)
        #expect(shared(0.25)?.label?.texts.first == "37.5" && shared(0.25)?.opacity == 0.5)
        #expect(shared(0.75)?.label?.texts.first == "2" && shared(0.75)?.opacity == 0.5)
        #expect(shared(1)?.label?.texts.first == "2" && shared(1)?.opacity == 1)
        #expect([0.49, 0.5, 0.51].allSatisfy { shared($0)?.opacity ?? 0 < 0.03 })
        // A week in a single month keeps its hours and comes with the frame.
        let way = labels(month.with(.month, month.month + 0.25).with(.week, month.week + 3))
        #expect(texts(way).map(\.first) == Array(repeating: "37.5", count: 6))
        #expect(way.map(\.opacity) == [1, 1, 1, 0.5, 1, 0.25])
    }

    @Test
    func `the hours go on the way to a year and to the days on site, the dates stay`() {
        let month = Pose.resting(.hours(.month))
        for part in [0.25, 0.5, 0.75] {
            let zoom = StripScale(month).zoom(forWidth: 33 - 3 * part)
            for pose in [month.with(.zoom, zoom), month.with(.share, 0.4 * part)] {
                let seen = labels(pose).map(\.opacity)
                #expect(seen.count == 5 && seen.allSatisfy { abs($0 - 1 + part) < 1e-6 })
            }
        }
        #expect(labels(.resting(.hours(.year))).isEmpty)
        #expect(labels(.resting(.attendance(.month))).isEmpty)
        #expect(texts(labels(.resting(.attendance(.week)))) == texts(labels(.resting())))
    }

    @Test
    func `the hours are gone before those of two weeks could meet`() {
        for width in [320.0, 402, 440, 1_024] {
            for step in 0...400 {
                let pose = Pose.resting(.hours(.month)).with(.zoom, 1 + Double(step) / 100)
                let isNarrow = StripScale(pose, width: width).width <= 30
                #expect(labels(pose, width: width).isEmpty == isNarrow)
            }
        }
    }

    @Test
    func `no hours stand below the weeks while the strip passes a month`() {
        let month = Pose.resting(.hours(.month))
        #expect(labels(month.with(.passing, 1)).isEmpty)
        #expect(labels(month.with(.passing, 0.75)).allSatisfy { $0.opacity == 0.25 })
    }

    @Test
    func `at the edges of the screen a date fades and is never cut`() {
        for step in 0...100 {
            let pose = Pose.resting().with(.week, Double(present) + Double(step) / 100)
            for mark in labels(pose, width: 390) {
                let middle = mark.label?.room.middle ?? 0
                #expect(middle > 7 && middle < 383)
                #expect(mark.opacity == 1 || middle < 20 || middle > 370)
            }
        }
    }
}

import HoursCore
import Testing

@testable import HoursScreen

struct WeekLabelsTests {
    private var scenario = Scenario()
    private var present: Int { Weeks.number(of: scenario.today) }

    /// Creates ordinary days from the middle of September to the middle of November, and two hours
    /// on the first of November, a Sunday.
    init() {
        scenario.addOrdinaryDays(Day(14, 9, 2_026)...Day(15, 11, 2_026))
        scenario.add("Project", on: Day(1, 11, 2_026), at(9)..<at(11))
    }

    /// Returns the labels of the weeks that are seen, beside the glass or in it.
    private func labels(_ pose: Pose, width: Double = 440, isOnGlass: Bool = false) -> [Mark] {
        let scale = StripScale(pose, width: width)
        return WeekLabels(
            scale: scale,
            texts: StripTexts(scenario.facts, .british),
            present: present,
            isOnGlass: isOnGlass,
        )
        .marks(of: scale.visible)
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
        let rooms = labels(.resting()).compactMap(\.label?.room)
        #expect(rooms.map { $0.middle.rounded() } == [52, 108, 164, 220, 276, 332, 388])
        #expect(rooms.allSatisfy { abs($0.width - 56) < 1e-9 })
        #expect(rooms.allSatisfy { abs(($0.top + $0.bottom) / 2 + 4.7 - 590) < 1e-9 })
    }

    @Test
    func `the week that is read and the present one stand out, everything in the glass does`() {
        let away = Pose.resting().with(.week, Double(present) - 2)
        let marks = labels(away)
        #expect(marks.map(\.tone) == [.soft, .soft, .soft, .ink, .soft, .now, .soft])
        let isRead = marks.map { $0.label?.style == Design.Label.read }
        #expect(isRead == [false, false, false, true, false, true, false])
        let glass = labels(away, isOnGlass: true)
        #expect(glass.allSatisfy { $0.tone == .ink && $0.label?.style == Design.Label.read })
        #expect(glass.compactMap(\.label?.room) == marks.compactMap(\.label?.room))
    }

    @Test
    func `the date of the present week is red as soon as it is clear of the glass`() {
        func tone(_ away: Double, _ zoom: Double = 0) -> Tone? {
            labels(.resting().with(.week, Double(present) + away).with(.zoom, zoom))
                .first { $0.label?.texts == ["12"] }?
                .tone
        }
        #expect([0, 0.79, -0.79].map { tone($0) } == [.ink, .ink, .ink])
        #expect([0.81, -0.81, 2].map { tone($0) } == [.now, .now, .now])
        #expect(tone(2, 0.49) == .now && tone(2, 0.51) == nil)
    }

    @Test
    func `the hours of the weeks take the place of the dates on the way to a month`() {
        func seen(_ zoom: Double, of open: Place.Open? = nil) -> (isDate: Bool, opacity: Double) {
            let marks = labels(.resting(open).with(.zoom, zoom))
            let isDate = texts(marks).contains(["28 Sep", "28"])
            return (isDate, marks.map(\.opacity).max() ?? 0)
        }
        #expect(seen(0) == (true, 1) && seen(0.25) == (true, 0.6875))
        #expect(seen(0.75) == (false, 0.6875) && seen(1) == (false, 1))
        let turn = [0.45, 0.49, 0.5, 0.51, 0.55].map { seen($0) }
        #expect(turn.allSatisfy { $0.opacity < 0.16 } && turn[2].opacity == 0)
        #expect(turn.map(\.isDate) == [true, true, false, false, false])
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
    func `the hours move with the frame, and only their own month counts for a week it leaves`() {
        let october = Months.number(of: scenario.today.month)
        let next = Pose.resting(.hours(.month), on: Day(5, 11, 2_026))
        let marks = labels(next.with(.month, Double(october) + 0.25))
        // The week of 26 October has the hours of its Sunday now.
        let hours = texts(marks).map(\.first)
        #expect(hours == ["37.5", "37.5", "37.5", "2", "37.5", "37.5"])
        #expect(marks.map(\.opacity) == [1, 1, 1, 1, 1, 0.25])
    }

    @Test
    func `the hours go on the way to a year and to the days on site, the dates stay`() {
        let month = Pose.resting(.hours(.month))
        for part in [0.1, 0.3] {
            let year = labels(month.with(.zoom, 1 + 4 * part)).map(\.opacity).max() ?? 0
            let days = labels(month.with(.share, part)).map(\.opacity).max() ?? 0
            #expect(0 < year && year < 1 && 0 < days && days < 1)
        }
        #expect(labels(.resting(.hours(.year))).isEmpty)
        #expect(labels(.resting(.attendance(.month))).isEmpty)
        #expect(texts(labels(.resting(.attendance(.week)))) == texts(labels(.resting())))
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

import HoursCore
import Testing

@testable import HoursScreen

struct WeekLabelsTests {
    private let today = Day(14, 10, 2_026)
    private var present: Int { Weeks.number(of: today) }

    /// Returns the labels of the weeks that are seen, beside the glass or in it.
    private func labels(_ pose: Pose, width: Double = 440, isOnGlass: Bool = false) -> [Mark] {
        let scale = StripScale(pose, width: width)
        return WeekLabels(
            scale: scale,
            texts: StripTexts(.british),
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
        #expect(tone(2, 0.49) == .now && tone(2, 0.5) == nil)
    }

    @Test
    func `dates go in the first half of the way to a month and stay on the days on site`() {
        let seen = [0, 0.25, 0.4, 0.5, 1, 5]
            .map { zoom in
                labels(.resting().with(.zoom, zoom)).map(\.opacity).max()
            }
        #expect(seen[0] == 1 && seen[1] == 0.6875)
        #expect(seen[2].map { 0 < $0 && $0 < 0.4 } == true)
        #expect(seen.suffix(3) == [nil, nil, nil])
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

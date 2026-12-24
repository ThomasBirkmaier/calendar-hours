import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripPictureTests {
    private static let zooms = [0.0, 0.4, 1, 1.3, 1.7, 2]
    private static let format = DateFormat(locale: Locale(identifier: "en_GB"))

    private let today = Day(14, 10, 2_026)

    private func scale(_ pose: Pose, width: Double = 440) -> StripScale {
        StripScale(pose, in: CGRect(x: 0, y: 350, width: width, height: 220))
    }

    private func picture(_ columns: [Int: WeekColumn]) -> StripPicture {
        StripPicture(columns, today: today, dates: Self.format)
    }

    @Test(arguments: zooms)
    func `the strip draws the weeks that are seen, and none that has not been read`(zoom: Double) {
        let columns = Dictionary(
            uniqueKeysWithValues: (0...105).map { ($0, WeekColumn.invented($0)) }
        )
        let picture = picture(columns)
        let pose = Pose(week: 80, zoom: zoom, firstWeek: 53, lastWeek: 105)
        let near = picture.marks(pose, on: scale(pose))
        #expect(near.count > 40 && near.count < 700)
        #expect(near.allSatisfy { $0.opacity > 0 && $0.opacity <= 1 })
        let far = Pose(week: 300, zoom: zoom, firstWeek: 280, lastWeek: 332)
        let unread = picture.marks(far, on: scale(far))
        #expect(!unread.isEmpty && unread.allSatisfy { $0.label != nil })
    }

    @Test
    func `the longest week or target of all years fills the height below the head`() {
        let long = WeekColumn.of([(30, .home), (30, .home)], target: nil)
        let short = WeekColumn.of([(8, .home)], target: 20)
        for (columns, most) in [
            ([80: short, 0: long], 60.0), ([80: short], 40),
            ([80: short, 0: .of([], target: 49)], 49),
        ] {
            let picture = picture(columns)
            let pose = Pose(week: 80, hours: picture.mostHours)
            let marks = picture.marks(pose, on: scale(pose))
            let block = marks.compactMap(\.block).first
            #expect(abs((block?.height ?? 0) + 2.5 - 8 * (220 - 24) / most) < 1e-6)
        }
    }

    @Test
    func `columns go evenly to their new heights when another reading holds a longer week`() {
        var screen = Screen.on(today)
        let week = Weeks.number(of: today)
        let short = WeekColumn.of([(8, .home)])
        let long = WeekColumn.of([(30, .home), (30, .home)], target: nil)
        let next = picture([week: short, week + 100: long])
        func height(_ picture: StripPicture, at moment: Date) -> Double {
            let marks = picture.marks(screen.pose(at: moment), on: screen.scale(at: moment))
            return marks.compactMap(\.block?.height).first.map(Double.init) ?? 0
        }
        let before = height(picture([week: short]), at: start)
        screen.fit(next, at: start)
        #expect(height(next, at: start) == before)
        let heights = stride(from: 0.0, through: 1.5, by: 0.05)
            .map { height(next, at: start + $0) }
        #expect(zip(heights, heights.dropFirst()).allSatisfy { $0 >= $1 })
        #expect(abs((heights.last ?? 0) + 2.5 - (before + 2.5) * 40 / 60) < 1e-6)
        // Neither a step nor another day changes what fills the height.
        screen.take(.tap(.settings(nil)), at: start + 2)
        screen.comeBack(on: today.advanced(by: 1), at: start + 9)
        #expect(screen.pose(at: start + 9).hours == 60)
        screen.reducesMotion = true
        screen.fit(picture([:]), at: start + 9)
        #expect(screen.pose(at: start + 9).hours == 40)
    }

    @Test(arguments: [375.0, 440, 1_280, 2_560])
    func `a year shows only its own weeks and months, and no dates`(width: Double) {
        let week = WeekColumn.of([(8, .home)], target: nil)
        let columns = Dictionary(uniqueKeysWithValues: (0...160).map { ($0, week) })
        let pose = Pose(week: 80, zoom: 2, firstWeek: 53, lastWeek: 105)
        let scale = scale(pose, width: width)
        let marks = picture(columns).marks(pose, on: scale)
        #expect(marks.compactMap(\.block).count == 53)
        #expect(marks.compactMap(\.label?.texts.last) == "JFMAMJJASOND".map(String.init))
        let year =
            (scale.middle(of: 53) - scale.width / 2)...(scale.middle(of: 105) + scale.width / 2)
        let rooms = marks.compactMap(\.label?.room)
        #expect(rooms.allSatisfy { year.contains($0.minX) && year.contains($0.maxX) })
    }
}

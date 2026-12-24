import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripPictureTests {
    private static let zooms = [0.0, 0.4, 1, 1.3, 1.7, 2]
    private static let format = DateFormat(locale: Locale(identifier: "en_GB"))

    private let today = Day(14, 10, 2_026)

    private func scale(_ pose: Pose, year: ClosedRange<Int>) -> StripScale {
        StripScale(pose, in: CGRect(x: 0, y: 350, width: 440, height: 220), year: year)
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
        let pose = Pose(week: 80, zoom: zoom)
        let near = picture.marks(pose, on: scale(pose, year: 53...105))
        #expect(near.count > 40 && near.count < 700)
        #expect(near.allSatisfy { $0.opacity > 0 && $0.opacity <= 1 })
        let far = Pose(week: 300, zoom: zoom)
        let unread = picture.marks(far, on: scale(far, year: 280...332))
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
            let pose = Pose(week: 80)
            let marks = picture(columns).marks(pose, on: scale(pose, year: 53...105))
            let block = marks.compactMap(\.block).first
            #expect(abs((block?.height ?? 0) + 2.5 - 8 * (220 - 24) / most) < 1e-6)
        }
    }

    @Test
    func `a year shows only its own weeks and no dates`() {
        let week = WeekColumn.of([(8, .home)], target: nil)
        let columns = Dictionary(uniqueKeysWithValues: (0...160).map { ($0, week) })
        let pose = Pose(week: 80, zoom: 2)
        let marks = picture(columns).marks(pose, on: scale(pose, year: 53...105))
        #expect(marks.compactMap(\.block).count == 53)
        #expect(marks.compactMap(\.label).allSatisfy { $0.side == .leading })
    }
}

import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripScaleTests {
    private static let frame = CGRect(x: 0, y: 350, width: 440, height: 220)
    private static let zooms = [0.0, 0.4, 1, 1.3, 1.7, 2]

    private func scale(
        _ pose: Pose,
        width: Double = 440,
        year: ClosedRange<Int> = 0...52,
    ) -> StripScale {
        StripScale(pose, in: CGRect(x: 0, y: 350, width: width, height: 220), year: year)
    }

    @Test(arguments: zooms, [0, 13.4, 26, 52])
    func `a point finds the week that is drawn there at every zoom`(zoom: Double, week: Double) {
        let scale = scale(Pose(week: week, zoom: zoom))
        #expect(scale.week(at: scale.cursor) == Int(week.rounded()))
        if zoom <= 1 { #expect(scale.cursor == 220) }
        for number in Int(week) - 3...Int(week) + 3 {
            #expect(scale.week(at: scale.middle(of: number) - scale.width * 0.49) == number)
            #expect(scale.week(at: scale.middle(of: number) + scale.width * 0.49) == number)
        }
        let seen = (scale.middle(of: scale.visible.lowerBound) + scale.width / 2)...440
        #expect(seen.lowerBound >= 0 && scale.middle(of: scale.visible.lowerBound - 1) < 0)
        #expect(seen.contains(scale.middle(of: scale.visible.upperBound) - scale.width / 2))
    }

    @Test(arguments: [0...51, 0...52, 0...53])
    func `a year fits between the margins and nothing runs then`(year: ClosedRange<Int>) {
        for week in stride(from: 0.0, through: 51, by: 0.5) {
            let scale = scale(Pose(week: week, zoom: 2), year: year)
            let ends = (scale.middle(of: 0), scale.middle(of: year.upperBound))
            #expect(abs(ends.0 - scale.width / 2 - 20) < 0.001)
            #expect(abs(ends.1 + scale.width / 2 - 420) < 0.001)
        }
    }

    @Test
    func `a year stands alone and in the middle of a wide window, narrower than a quarter`() {
        let scale = scale(Pose(week: 26, zoom: 2), width: 2_560)
        #expect(scale.cursor == 1_280 && abs(scale.middle(of: 26) - 1_280) < 0.001)
        #expect(scale.width < 38 && scale.zoom(forWidth: scale.width) == 2)
        #expect(scale.visibility(of: 0) == 1 && scale.visibility(of: 53) == 0)
        #expect(self.scale(Pose(week: 26, zoom: 1)).visibility(of: 53) == 1)
    }

    @Test(arguments: zooms)
    func `a window that has no size yet does not stop the app`(zoom: Double) {
        let pose = Pose(zoom: zoom)
        let strip = Room(size: .zero).strip(pose, days: 5)
        let scale = StripScale(pose, in: strip, year: 0...52)
        #expect(scale.width >= 1 && scale.zoom(forWidth: 1).isFinite)
        let week = WeekColumn.of([(8, .home)])
        let weeks = Dictionary(uniqueKeysWithValues: (0...52).map { ($0, week) })
        let picture = StripPicture(weeks)
        let blocks = picture.marks(pose, on: scale).compactMap(\.block)
        #expect(!blocks.isEmpty)
        #expect(blocks.allSatisfy { $0.minY.isFinite && $0.height >= 0 })
    }
}

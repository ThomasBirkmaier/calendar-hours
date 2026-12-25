import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripScaleTests {
    private static let frame = Box(left: 0, top: 350, width: 440, height: 220)
    private static let zooms = [0.0, 0.4, 1, 2.2, 3.8, 5]

    private let today = Day(14, 10, 2_026)

    private func scale(
        week: Double,
        zoom: Double = 0,
        width: Double = 440,
        year: ClosedRange<Int> = 0...52,
        share: Double = 0,
    ) -> StripScale {
        var pose = Pose(week: week, zoom: zoom, share: share)
        pose.firstWeek = Double(year.lowerBound)
        pose.lastWeek = Double(year.upperBound)
        return StripScale(pose, width: width)
    }

    @Test(arguments: zooms, [0, 13.4, 26, 52])
    func `a point finds the week that is drawn there at every zoom`(zoom: Double, week: Double) {
        let scale = scale(week: week, zoom: zoom)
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
            for (width, share, left, right) in [
                (440.0, 0.0, 20.0, 20.0), (440, 1, 28, 14), (390, 0, 14, 8), (390, 1, 25, 8),
            ] {
                let scale = scale(week: week, zoom: 5, width: width, year: year, share: share)
                let ends = (scale.middle(of: 0), scale.middle(of: year.upperBound))
                #expect(abs(ends.0 - scale.width / 2 - left) < 0.001)
                #expect(abs(ends.1 + scale.width / 2 - width + right) < 0.001)
            }
        }
    }

    @Test
    func `a week is narrower on a small screen, and no width of the window makes it jump`() {
        let widths = stride(from: 390.0, through: 440, by: 1)
            .map { width in [0.0, 1].map { scale(week: 26, zoom: $0, width: width).width } }
        #expect(widths.first?.map { $0.rounded() } == [52, 34])
        #expect(widths.last?.map { $0.rounded() } == [56, 38])
        for (narrow, wide) in zip(widths, widths.dropFirst()) {
            #expect(zip(narrow, wide).allSatisfy { $0 <= $1 && $1 < $0 + 0.3 })
        }
    }

    @Test(arguments: [390.0, 440])
    func `on a phone the way to the year goes evenly through the quarter`(width: Double) {
        let widths = [0.0, 1, 2, 3, 4, 5]
            .map { log(scale(week: 26, zoom: $0, width: width).width) }
        let steps = zip(widths, widths.dropFirst()).map { $0 - $1 }
        #expect(steps.allSatisfy { abs($0 / steps[0] - 1) < 0.07 })
    }

    @Test(arguments: [375.0, 440, 1_280, 2_560])
    func `right after a few weeks the way to a year passes the quarter evenly in every window`(
        width: Double
    ) {
        let poses = Self.zooms.map { zoom in
            Pose(week: 26, zoom: zoom, firstWeek: 0, lastWeek: 52).with(.evenness, 1)
        }
        let scales = poses.map { StripScale($0, width: width) }
        let (first, last) = (log(scales[0].width), log(scales[5].width))
        for (zoom, scale) in zip(Self.zooms, scales) {
            #expect(abs(log(scale.width) - first - (last - first) * zoom / 5) < 1e-9)
            #expect(abs(scale.zoom(forWidth: scale.width) - zoom) < 1e-9)
            // What has room at rest does not depend on it.
            #expect(scale.width(at: 1) == self.scale(week: 26, zoom: 1, width: width).width)
        }
        for (zoom, scale) in zip(Self.zooms, scales) where zoom == 0 || zoom == 5 {
            #expect(scale.width == self.scale(week: 26, zoom: zoom, width: width).width)
        }
    }

    @Test
    func `the cursor sets out gently from the middle to its place in the year`() {
        let places = [1, 2, 3, 4, 5].map { scale(week: 0, zoom: $0).cursor - 220 }
        let whole = -26 * 400.0 / 53
        for (place, part) in zip(places, [0, 5.0 / 32, 0.5, 27.0 / 32, 1]) {
            #expect(abs(place - whole * part) < 1e-9)
        }
    }

    @Test
    func `a year stands alone and in the middle of a wide window, narrower than a quarter`() {
        let scale = scale(week: 26, zoom: 5, width: 2_560)
        #expect(scale.cursor == 1_280 && abs(scale.middle(of: 26) - 1_280) < 0.001)
        #expect(scale.width < 38 && scale.zoom(forWidth: scale.width) == 5)
        #expect(scale.visibility(of: 0) == 1 && scale.visibility(of: 53) == 0)
        #expect(self.scale(week: 26, zoom: 1).visibility(of: 53) == 1)
    }

    @Test(arguments: zooms, [0.0, 40, 120, 174])
    func `a window that has no size yet or is very narrow does not stop the app`(
        zoom: Double,
        width: Double,
    ) {
        let pose = Pose(zoom: zoom, firstWeek: 0, lastWeek: 52)
        let strip = Room(size: Size(width: width, height: 0)).strip(pose)
        let scale = StripScale(pose, telling: today, in: strip, on: .sharpest)
        #expect(scale.width >= 1 && scale.zoom(forWidth: 1).isFinite)
        let week = WeekColumn.of([(8, .home)])
        let weeks = Dictionary(uniqueKeysWithValues: (0...52).map { ($0, week) })
        let picture = StripPicture(weeks, today: today)
        let blocks = picture.marks(on: scale).compactMap(\.block)
        #expect(!blocks.isEmpty)
        #expect(blocks.allSatisfy { $0.top.isFinite && $0.height >= 0 })
        for grasp in [0, 1.13] {
            let held = StripScale(
                pose.with(.grasp, grasp),
                telling: today,
                in: strip,
                on: .sharpest,
            )
            let runner = picture.runner(on: held)
            #expect(!runner.marks.isEmpty && runner.box.width > 0 && runner.rest.width > 0)
            let points = runner.marks.flatMap(\.points)
            #expect(points.allSatisfy { $0.left.isFinite && $0.top.isFinite })
        }
    }
}

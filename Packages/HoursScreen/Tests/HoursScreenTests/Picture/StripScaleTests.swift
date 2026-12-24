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

    private func labels(_ scale: StripScale) -> [Mark] {
        scale.labels(Formats.british.dates, today: today)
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
        let scale = StripScale(pose, in: strip, on: .sharpest)
        #expect(scale.width >= 1 && scale.zoom(forWidth: 1).isFinite)
        let week = WeekColumn.of([(8, .home)])
        let weeks = Dictionary(uniqueKeysWithValues: (0...52).map { ($0, week) })
        let picture = StripPicture(weeks, today: today, formats: .british)
        let blocks = picture.marks(on: scale).compactMap(\.block)
        #expect(!blocks.isEmpty)
        #expect(blocks.allSatisfy { $0.top.isFinite && $0.height >= 0 })
        for grasp in [0, 1.13] {
            let held = StripScale(pose.with(.grasp, grasp), in: strip, on: .sharpest)
            let runner = picture.runner(on: held)
            #expect(!runner.marks.isEmpty && runner.box.width > 0 && runner.rest.width > 0)
            let points = runner.marks.flatMap(\.points)
            #expect(points.allSatisfy { $0.left.isFinite && $0.top.isFinite })
        }
    }

    @Test(arguments: zooms, [1_300.0, 1_345.4, 1_352.5])
    func `no label has a part of the room of another one`(zoom: Double, week: Double) {
        let year = Weeks.touching(Period(.year, containing: Weeks.thursday(of: Int(week))))
        let labels = labels(scale(week: week, zoom: zoom, year: year)).compactMap(\.label)
        #expect(labels.count > 8)
        for (index, one) in labels.enumerated() {
            #expect(one.room.width > 0 && !one.texts.isEmpty)
            for other in labels.dropFirst(index + 1) {
                #expect(one.room.overlap(with: other.room) < 0.001)
            }
        }
    }

    @Test
    func `a date says its month only when that is not the month below it`() {
        let number = Weeks.number(of: today)
        let marks = labels(scale(week: Double(number)))
        let dates = marks.filter { $0.label?.side == .center }
        #expect(
            dates.compactMap(\.label?.texts) == [
                ["14"], ["21"], ["28 Sep", "28"], ["5"], ["12"], ["19"], ["26"], ["2"], ["9"],
            ]
        )
        #expect(dates.filter { $0.tone == .today }.compactMap(\.label?.texts) == [["12"]])
        let months = marks.filter { $0.label?.side == .leading }.compactMap(\.label)
        #expect(months.map(\.texts).prefix(2) == [["September", "Sep"], ["October", "Oct"]])
        // The name of October starts at its first column, which is that of 28 September.
        let first = dates.first { $0.label?.texts.first == "28 Sep" }?.label
        #expect(first?.room.left == months[1].room.left)
    }

    /// Three letters take up to 26 points.
    @Test(arguments: [375.0, 390, 393, 402, 420, 430, 440])
    func `in a year every month has a name, all of them in the same form`(width: Double) {
        for number in 2_026...2_036 {
            let year = Weeks.touching(Period(.year, containing: Day(1, 6, number)))
            let scale = scale(week: Double(year.lowerBound), zoom: 5, width: width, year: year)
            let names = labels(scale).filter { $0.opacity > 0 }.compactMap(\.label)
            let forms = width > 400 ? [["Jan", "J"], ["Feb", "F"]] : [["J"], ["F"]]
            #expect(names.count == 12 && names.map(\.texts).prefix(2) == forms[...])
            #expect(names.allSatisfy { $0.room.width > (width > 400 ? 28 : 24) })
            for (index, name) in names.enumerated() {
                // The name stands below the columns of its month.
                let first = Weeks.first(in: Period(.month, containing: Day(1, index + 1, number)))
                let next = Weeks.first(
                    in: Period(.month, containing: Day(1, index + 1, number)).advanced(by: 1)
                )
                let middle = (scale.middle(of: first) + scale.middle(of: next - 1)) / 2
                #expect(abs(name.room.middle - middle) < scale.width)
            }
        }
    }

    @Test
    func `the names of the months fade and never stand twice while a year comes on show`() {
        var opacities = [1.0]
        for step in 0...100 {
            let seen = labels(scale(week: 26, zoom: 1 + Double(step) / 25))
                .filter { $0.opacity > 0 && $0.label?.room.top == 589 }
            #expect(Set(seen.compactMap(\.label?.side)).count <= 1)
            let opacity = seen.first?.opacity ?? 0
            #expect(seen.allSatisfy { $0.opacity == opacity })
            #expect(abs(opacity - (opacities.last ?? 0)) < 0.04)
            opacities.append(opacity)
        }
        #expect(opacities.min() == 0 && opacities.last == 1)
    }

    @Test
    func `the name of a month stays on the screen while a part of the month does`() {
        let number = Weeks.first(in: Period(.month, containing: today))
        for step in 0...40 {
            let week = Double(number) + Double(step) / 10
            let names = labels(scale(week: week, zoom: 0)).compactMap(\.label)
                .filter { $0.side == .leading }
            #expect(names.allSatisfy { $0.room.left >= 12 && $0.room.right <= 428 })
            #expect(names.contains { $0.texts == ["October", "Oct"] })
        }
    }
}

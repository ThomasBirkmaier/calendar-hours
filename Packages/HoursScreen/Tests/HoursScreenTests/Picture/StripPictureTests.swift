import Foundation
import HoursCore
import Testing

@testable import HoursScreen

struct StripPictureTests {
    private static let zooms = [0.0, 0.4, 1, 2.2, 3.8, 5]
    /// The most by which two edges on whole pixels miss a height.
    private static let nearly = 0.34

    private let today = Day(14, 10, 2_026)

    private func scale(_ pose: Pose, width: Double = 440) -> StripScale {
        StripScale(pose, width: width)
    }

    private func picture(_ columns: [Int: WeekColumn]) -> StripPicture {
        StripPicture(columns, today: today)
    }

    @Test(arguments: zooms)
    func `the strip draws the weeks that are seen, and none that has not been read`(zoom: Double) {
        let columns = Dictionary(
            uniqueKeysWithValues: (0...105).map { ($0, WeekColumn.invented($0)) }
        )
        let picture = picture(columns)
        let pose = Pose(week: 80, zoom: zoom, firstWeek: 53, lastWeek: 105)
        let near = picture.marks(on: scale(pose))
        #expect(near.count > 40 && near.count < 700)
        #expect(near.allSatisfy { $0.opacity > 0 && $0.opacity <= 1 })
        let far = Pose(week: 300, zoom: zoom, firstWeek: 280, lastWeek: 332)
        let unread = picture.marks(on: scale(far))
        #expect(!unread.isEmpty)
        #expect(unread.compactMap(\.block) == [picture.runner(on: scale(far)).box])
        #expect(unread.allSatisfy { $0.weight != Pixels.sharpest.width(Design.Line.target) })
    }

    @Test
    func `fine lines run over the whole strip above and below the columns`() {
        let picture = picture([80: .of([(8, .home)], target: 36)])
        let marks = picture.marks(on: scale(Pose(week: 80)))
        let lines = marks.filter { $0.tone == .line }
        #expect(lines.map { $0.line.map { $0.top.rounded() } } == [[350, 350], [570, 570]])
        #expect(lines.map { $0.line.map(\.left) } == [[0, 440], [0, 440]])
        // The space of the days takes away what lies behind it, but not the line of the columns.
        let gap = marks.lastIndex { $0.tone == .open && $0.block?.bottom == 570 }
        let line = marks.lastIndex { $0.tone == .line }
        #expect(gap != nil && line ?? 0 > gap ?? .max)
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
            let marks = picture.marks(on: scale(pose))
            let block = marks.first { $0.block != nil && $0.tone != .open }?.block
            #expect(abs((block?.height ?? 0) - 8 * (220 - 18) / (most + 2.4)) < Self.nearly)
        }
    }

    @Test
    func `columns go evenly to their new heights when another reading holds a longer week`() {
        var screen = Screen.on(today)
        let week = Weeks.number(of: today)
        let short = WeekColumn.of([(8, .home)])
        let long = WeekColumn.of([(30, .home), (30, .home)], target: nil)
        let next = picture([week: short, week + 100: long])
        screen.fit(picture([week: short]), at: start - 9)
        func height(_ picture: StripPicture, at moment: Date) -> Double {
            let marks = picture.marks(on: screen.scale(at: moment))
            return marks.compactMap(\.block?.height).first ?? 0
        }
        let before = height(picture([week: short]), at: start)
        screen.fit(next, at: start)
        #expect(height(next, at: start) == before)
        let heights = stride(from: 0.0, through: 1.5, by: 0.05)
            .map { height(next, at: start + $0) }
        #expect(zip(heights, heights.dropFirst()).allSatisfy { $0 >= $1 })
        #expect(abs((heights.last ?? 0) - before * 42.4 / 62.4) < Self.nearly)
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
        let pose = Pose(week: 80, zoom: 5, firstWeek: 53, lastWeek: 105)
        let scale = scale(pose, width: width)
        let marks = picture(columns).marks(on: scale)
        #expect(marks.compactMap(\.block).count == 53 + 1)
        #expect(marks.allSatisfy { $0.label == nil })
        let names = picture(columns).runner(on: scale).months.compactMap(\.name.label)
        #expect(names.compactMap(\.texts.last?.first) == Array("JFMAMJJASOND"))
        let year =
            (scale.middle(of: 53) - scale.width / 2)...(scale.middle(of: 105) + scale.width / 2)
        #expect(names.map(\.room).allSatisfy { year.contains($0.left) && year.contains($0.right) })
    }

    @Test(arguments: [375.0, 390, 402, 440, 1_024, 1_280, 1_728, 2_560], [1.0, 2, 3])
    func `all bars of a year are equally wide on the pixels of the screen`(
        width: Double,
        density: Double,
    ) {
        let hours = WeekColumn.of([(8, .onSite), (8, .home)], target: nil)
        let columns = Dictionary(uniqueKeysWithValues: (0...52).map { ($0, hours) })
        let strip = Box(left: 0, top: 350, width: width, height: 220)
        for week in [0.0, 26, 33.4] {
            let pose = Pose(week: week, zoom: 5, lastWeek: 52)
            let scale = StripScale(pose, telling: today, in: strip, on: Pixels(density: density))
            let bars = picture(columns).marks(on: scale).compactMap(\.block).dropLast()
            #expect(bars.count == 2 * 53)
            #expect(Set(bars.map { ($0.width * density * 1_000).rounded() }).count == 1)
        }
    }

    @Test(arguments: [nil, Place.Open.hours(.month), .hours(.year), .attendance(.month)])
    func `the glass shows the weeks at the same places in their full tones`(open: Place.Open?) {
        let present = Weeks.number(of: today)
        let columns = Dictionary(
            uniqueKeysWithValues: (present - 52...present + 52)
                .map { ($0, WeekColumn.invented($0)) }
        )
        let picture = picture(columns)
        let scale = scale(.resting(open, on: today))
        let marks = picture.marks(on: scale)
        let runner = picture.runner(on: scale, isBent: false)
        #expect(marks.last?.tone == .pane && marks.last?.block == runner.box)
        #expect(marks.last?.corners?.upper == runner.radius)
        let blocks = runner.marks.compactMap(\.block)
        #expect(!blocks.isEmpty && blocks.allSatisfy(marks.compactMap(\.block).contains))
        // All that is seen of a week in the glass belongs to those that it covers.
        #expect(blocks.allSatisfy { $0.right > runner.box.left - scale.width })
        #expect(blocks.allSatisfy { $0.left < runner.box.right + scale.width })
        #expect(runner.marks.contains { $0.tone == .site && $0.blend == nil })
        #expect(marks.allSatisfy { ![.site, .home].contains($0.tone) })
        #expect(!runner.cursor.isEmpty && runner.cursor.allSatisfy { $0.tone == .now })
    }

    @Test
    func `the rims bend the weeks and no text, or do neither of both`() {
        let present = Weeks.number(of: today)
        let picture = picture([present: .of([(8, .onSite), (8, .onSite)], target: 36)])
        let scale = scale(.resting(.hours(.month), on: today))
        let bent = picture.runner(on: scale)
        let plain = picture.runner(on: scale, isBent: false)
        // Both days and their space, but not the line of the target.
        #expect(bent.marks.count { !$0.points.isEmpty } == 3)
        #expect(plain.marks.allSatisfy(\.points.isEmpty) && plain.marks.count == bent.marks.count)
        #expect(plain.box == bent.box)
        #expect(bent.labels == plain.labels && bent.cursor == plain.cursor)
    }

    @Test
    func `the names of the months lie in front of the glass, whole and unbent`() {
        let scale = scale(.resting(.hours(.month), on: today))
        let runner = picture([:]).runner(on: scale)
        #expect(runner.months == picture([:]).runner(on: scale, isBent: false).months)
        let texts = (runner.labels + picture([:]).marks(on: scale)).compactMap(\.label?.texts)
        #expect(!texts.contains(["October", "Oct"]))
        #expect(runner.months.contains { $0.name.label?.texts == ["October", "Oct"] })
    }

    @Test
    func `the glass shows the date of its week in ink, but neither its month nor a frame`() {
        let week = picture([:]).runner(on: scale(.resting(on: today)))
        // It also reaches a little into the room of the dates beside it.
        #expect(week.labels.map(\.label?.texts.last) == ["5", "12", "19"])
        #expect(week.labels.map(\.tone) == [.soft, .ink, .soft])
        #expect(week.marks.allSatisfy { $0.label == nil && $0.frame == nil && $0.fade == nil })
        #expect(picture([:]).runner(on: scale(.resting(.hours(.year)))).labels.isEmpty)
    }

    /// The glass cuts no text into two tones, neither while the strip runs nor under a finger.
    @Test(
        arguments: [nil, Place.Open.hours(.month), .attendance(.week), .attendance(.month)],
        [0.0, 1],
    )
    func `each text lies as a whole in front of the glass or beside it`(
        open: Place.Open?,
        grasp: Double,
    ) {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(28, 9, 2_026)...Day(30, 10, 2_026))
        let picture = scenario.picture
        let rest = Pose.resting(open, on: today).with(.grasp, grasp)
        for step in stride(from: 0, through: 30, by: 2) {
            let width = [320.0, 390, 440][step % 3]
            let scale = scale(rest.with(.week, rest.week + Double(step) / 30), width: width)
            let glass = RunnerShape(on: scale).box
            let runner = picture.runner(on: scale)
            let beside = picture.marks(on: scale).compactMap(\.label)
            let inFront = runner.labels.compactMap(\.label)
            #expect(!inFront.isEmpty && inFront.count == runner.labels.count)
            #expect(inFront.allSatisfy { $0.room.overlap(with: glass) > 0 })
            #expect(beside.allSatisfy { $0.room.overlap(with: glass) <= 0 })
            #expect(Set(beside).isDisjoint(with: inFront))
            // None is missing.
            let letters = WeekdayLabels(scale: scale).marks.count
            #expect(beside.count - letters + inFront.count == picture.labels(on: scale).count)
        }
    }

    @Test
    func `under a finger the glass is larger, but that of the system grows by itself`() {
        let pose = Pose.resting(on: today)
        let runner = picture([:]).runner(on: scale(pose.with(.grasp, 1)))
        #expect(runner.rest == picture([:]).runner(on: scale(pose)).box)
        #expect(runner.box.width > runner.rest.width)
        let growth = [0, 0.5, 1, 1.1]
            .map { picture([:]).runner(on: scale(pose.with(.grasp, $0))).growth }
        #expect(growth == [0, 0.5, 1, 1])
    }
}

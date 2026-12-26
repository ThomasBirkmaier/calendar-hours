import HoursCore
import Testing

@testable import HoursScreen

/// What stands below the weeks and in the year of a wide window.
struct WideLabelsTests {
    private static let page = Size(width: 860, height: 600)
    private static let sheet = Size(width: 1_120, height: 720)
    private static let large = Size(width: 1_512, height: 944)

    /// Ordinary days from August to November 2026, read on 14 October.
    private let picture: StripPicture

    init() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(3, 8, 2_026)...Day(27, 11, 2_026))
        picture = scenario.picture
    }

    /// Returns the scale of a window at rest, or with the pose changed.
    private func scale(
        _ window: Size,
        _ open: Place.Open?,
        on day: Day = Day(14, 10, 2_026),
        _ change: ((inout Pose) -> Void)? = nil,
    ) -> StripScale {
        let room = Room.window(window)
        var pose = Pose.resting(open, on: day, in: room.arrangement)
        change?(&pose)
        return StripScale(pose, telling: day, in: room.stripSpace(pose), on: room.pixels)
    }

    /// Returns the labels below the weeks by the numbers of these.
    private func below(_ scale: StripScale) -> [Int: Mark] {
        let marks = WeekLabels(scale: scale, texts: picture.texts, present: picture.present)
            .marks(of: scale.visible)
        return Dictionary(marks.map { (scale.week(at: $0.label?.room.middle ?? 0), $0) }) { $1 }
    }

    private func months(_ scale: StripScale) -> [MonthLabel] {
        MonthLabels(scale: scale, texts: picture.texts).labels()
    }

    @Test(arguments: [page, sheet, large])
    func `an open month changes the texts below its own weeks only`(window: Size) {
        let october = Weeks.touching(Period(.month, containing: Day(14, 10, 2_026)))
        let (week, month) = (below(scale(window, nil)), below(scale(window, .hours(.month))))
        #expect(month.count > 10 && month.keys == week.keys)
        for (number, mark) in month {
            guard october.contains(number) else {
                #expect(mark == week[number] && mark.tone == .soft)
                continue
            }
            let hours = number == october.lowerBound ? "13.5" : "37.5"
            #expect(mark.label?.texts.first == hours && mark.tone == .ink && mark.opacity == 1)
            #expect(mark.label?.style == Design.Label.read)
        }
        // On the way the date of a week has gone before its hours come.
        let turn = [0.4, 0.5, 0.6]
            .map { zoom in
                below(scale(window, .hours(.month)) { $0.zoom = zoom })
            }
        #expect(turn.map { $0[october.upperBound]?.label?.texts.first } == ["26", nil, "37.5"])
        #expect(turn.allSatisfy { $0[october.upperBound + 1] == week[october.upperBound + 1] })
    }

    @Test(arguments: [page, sheet])
    func `over the days on site all dates stay, those of the month that is read in ink`(
        window: Size
    ) {
        let scale = scale(window, .attendance(.month))
        let (dates, october) = (below(scale), picture.present - 2...picture.present + 2)
        #expect(
            october.compactMap { dates[$0]?.label?.texts.last } == ["28", "5", "12", "19", "26"]
        )
        #expect(dates.allSatisfy { ($0.value.tone == .ink) == october.contains($0.key) })
        #expect(dates.values.allSatisfy { $0.opacity == 1 || $0.opacity == 0 })
        // The names of the months stay below them.
        #expect(
            months(scale).allSatisfy { abs(($0.name.label?.foot ?? 0) - scale.base - 39) < 1e-9 }
        )
        // Going on, the hours of the month leave before its dates come.
        let turn = [0.4, 0.5, 0.6]
            .map { share in
                below(self.scale(window, .hours(.month)) { $0.share = share })
            }
        #expect(turn.map { $0[picture.present]?.label?.texts.first } == ["37.5", nil, "12"])
    }

    @Test(arguments: [page, sheet, large, Size(width: 1_120, height: 860)])
    func `a date with its month is clear of the line of the month and of the glass`(
        window: Size
    ) throws {
        // Monday, 31 August, whose week belongs to September.
        let long = Weeks.number(of: Day(31, 8, 2_026))
        for way in -3...3 {
            let day = Day(2, 9, 2_026).advanced(by: 7 * way)
            let scale = scale(window, nil, on: day)
            let mark = try #require(below(scale)[long])
            let text = try #require(mark.label?.drawn)
            let glass = RunnerShape(on: scale).box
            #expect(mark.opacity == 1 || abs(way) == 3)
            if way == 0 {
                let isLong = mark.label?.texts.first == "31 Aug"
                #expect(isLong == (scale.width >= 52) && abs(text.middle - glass.middle) < 1e-6)
            } else if mark.label?.texts.first == "31 Aug" {
                #expect(text.right < glass.left || text.left > glass.right)
                // It begins 6 behind the line, or stands in the middle where that is further.
                let aside = max(23.25 + 6 - scale.width / 2, 0)
                #expect(abs(text.middle - scale.middle(of: long) - aside) < 1e-6)
            } else {
                // Only right before the glass it has no room.
                #expect(way == 1 && scale.width < 56.5)
            }
        }
        // One form goes before the other one comes.
        let ways = (0...40)
            .map { step in
                below(scale(window, nil, on: Day(2, 9, 2_026)) { $0.week += Double(step) / 20 })[
                    long
                ]
            }
        for (one, next) in zip(ways, ways.dropFirst())
        where one?.label?.texts != next?.label?.texts {
            #expect(max(one?.opacity ?? 0, next?.opacity ?? 0) < 0.11)
        }
    }

    @Test(
        arguments: [page, sheet, large],
        [Place.Open?.none, .hours(.month), .attendance(.month)],
    )
    func `no text below the strip is ever cut by the edge of the window`(
        window: Size,
        open: Place.Open?,
    ) {
        for step in 0...8 {
            let scale = scale(window, open) { $0.week += Double(step) / 8 }
            for mark in below(scale).values where mark.opacity > 0 {
                let text = mark.label?.drawn ?? .zero
                #expect(text.left > 0 && text.right < window.width)
                // The room of a date is that of two digits.
                #expect(mark.opacity == 1 || min(text.left, window.width - text.right) < 17)
            }
        }
    }

    @Test(arguments: [page, sheet, large], [Place.Open?.none, .hours(.month)])
    func `on the way to a year no date is seen any more where it would touch the next one`(
        window: Size,
        open: Place.Open?,
    ) {
        for step in 0...40 {
            let scale = scale(window, open) { pose in
                (pose.passing, pose.evenness) = open == nil ? (1, 1) : (0, 0)
                pose.zoom = pose.zoom.mixed(with: Pose.zooms.upperBound, Double(step) / 40)
            }
            let marks = below(scale).sorted { $0.key < $1.key }.map(\.value)
            let texts = marks.filter(\.isSeen).compactMap(\.label?.drawn)
            #expect(texts.count > 10 || step > 5)
            #expect(zip(texts, texts.dropFirst()).allSatisfy { $0.right < $1.left })
        }
    }

    @Test
    func `the present week has a red date, and a tick where hours stand`() {
        func signs(_ open: Place.Open?, on day: Day) -> (date: Tone?, tick: Double) {
            let scale = scale(Self.sheet, open, on: day)
            let tick = TickPicture(scale: scale).now(picture.present)
            return (below(scale)[picture.present]?.tone, tick.opacity)
        }
        #expect(signs(nil, on: Day(23, 9, 2_026)) == (.now, 0))
        #expect(signs(.hours(.month), on: Day(23, 9, 2_026)) == (.now, 0))
        #expect(signs(.hours(.month), on: Day(7, 10, 2_026)) == (.ink, 1))
        #expect(signs(.attendance(.month), on: Day(7, 10, 2_026)) == (.now, 0))
        #expect(signs(.hours(.year), on: Day(7, 10, 2_026)) == (nil, 0))
    }

    @Test(arguments: [
        (Size(width: 760, height: 700), "Sep"), (page, "Sep"),
        (Size(width: 1_086, height: 720), "September"), (large, "September"),
    ])
    func `each month of a year stands between its lines, in full where all have room`(
        window: Size,
        name: String,
    ) {
        let scale = scale(window, .hours(.year))
        let labels = months(scale)
        #expect(labels.count == 12 && labels[8].name.label?.texts.first == name)
        let lines = TickPicture(scale: scale).marks(of: scale.visible)
            .filter { $0.opacity > 0 && $0.line.last?.top == scale.base + 43 }
            .compactMap(\.line.first?.left)
        let edges =
            [scale.place(of: scale.pose.firstWeek) - scale.width / 2] + lines
            + [scale.place(of: scale.pose.lastWeek) + scale.width / 2]
        for (label, (left, right)) in zip(labels, zip(edges, edges.dropFirst())) {
            let rooms = [label.name, label.figure].compactMap(\.?.label?.room)
            #expect(rooms.allSatisfy { abs($0.middle - (left + right) / 2) < 1e-6 })
            #expect(
                label.name.opacity == 1 && (label.name.label?.drawn?.width ?? 99) < right - left
            )
        }
        // The letters of the weekdays beside it change none of them.
        let ofDays = months(self.scale(window, .attendance(.year)))
        #expect(ofDays.map(\.name.label?.texts) == labels.map(\.name.label?.texts))
    }

    @Test(
        arguments: [page, sheet, large],
        [Place.Open?.none, .hours(.month), .hours(.year), .attendance(.month), .attendance(.year)],
    )
    func `at rest no label of a wide window has a part of the room of another one`(
        window: Size,
        open: Place.Open?,
    ) {
        for week in [-6, -5, -1] {
            let scale = scale(window, open, on: Day(14, 10, 2_026).advanced(by: 7 * week))
            let marks =
                Array(below(scale).values)
                + months(scale).flatMap { [$0.name, $0.figure].compactMap(\.self) }
            let rooms = marks.filter(\.isSeen).compactMap(\.label?.room)
            #expect(rooms.count > 15)
            for (index, room) in rooms.enumerated() {
                #expect(rooms.dropFirst(index + 1).allSatisfy { $0.overlap(with: room) < 1e-6 })
            }
        }
    }
}

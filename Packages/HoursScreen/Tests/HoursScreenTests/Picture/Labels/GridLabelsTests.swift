import HoursCore
import Testing

@testable import HoursScreen

struct GridLabelsTests {
    private let today = Day(14, 10, 2_026)
    private var present: Int { Weeks.number(of: today) }
    /// On site, off with work, at home, off, still open and a weekend with work.
    private let week = WeekColumn.of([
        (8, .onSite), (3, .off), (8, .home), (0, .off), (0, .open), (2, nil), (0, nil),
    ])

    /// Returns the zoom at which a day of the month that is read has come so far to a month.
    private static func zoom(forTone part: Double) -> Double {
        let steps = (0...10_000).map { Double($0) / 10_000 }
        return steps.first { Pose.resting().with(.zoom, $0).oneMonth >= part } ?? 0
    }

    /// Returns the texts in the grid of the present week and the next one, on a strip whose glass
    /// stands somewhere else unless the weeks are to be read.
    private func dates(_ pose: Pose, width: Double = 440) -> [Mark] {
        let scale = StripScale(pose, width: width)
        let columns = [present, present + 1].map { column($0, on: scale) }
        return GridLabels(
            scale: scale,
            shape: RunnerShape(on: scale),
            texts: StripTexts(.none(on: today), .british),
            today: today,
        )
        .dates(in: columns)
    }

    private func column(_ number: Int, on scale: StripScale) -> ColumnPicture {
        let nearness = Nearness(scale.pose, isOnGlass: false)
        return ColumnPicture(column: week, number: number, scale: scale, nearness: nearness)
    }

    private func texts(_ marks: [Mark]) -> [String?] { marks.map(\.label?.texts.first) }

    @Test
    func `each day in the grid has its date in the middle of its block`() {
        let pose = Pose.resting(.attendance(.month))
        let marks = dates(pose)
        // Neither a day off without work nor one without a record has a date, nor has a weekend.
        #expect(Set(texts(marks)) == ["12", "13", "14", "19", "20", "21"] && marks.count == 6)
        let scale = StripScale(pose)
        let monday = marks.first { $0.label?.texts == ["12"] }?.label
        #expect(abs((monday?.room.middle ?? 0) - scale.middle(of: present)) < 1e-9)
        #expect(abs((monday?.room.level ?? 0) - scale.level(of: .monday)) < 1e-9)
        #expect(marks.allSatisfy { $0.opacity == 1 && $0.label?.room.height == 16 })
        #expect(texts(marks.filter { $0.label?.style == Design.Label.today }) == ["14"])
    }

    @Test
    func `a date stands out from its day, whether that is read or not`() {
        let tones = Dictionary(grouping: dates(.resting(.attendance(.week))), by: \.tone)
            .mapValues(texts)
        // The present week lies in the glass and the next one beside it, each with a day off.
        #expect(tones[.siteText] == ["12"] && tones[.ink] == ["14"])
        #expect(tones[.awayText] == ["19"] && tones[.soft] == ["13", "21", "20"])
        // Beside the glass, the days of the month have nearly their full tone.
        let month = dates(.resting(.attendance(.month)))
        #expect(month.count { $0.tone == .siteText } == 2)
        #expect(month.count { $0.blend == Mark.Blend(tone: .ink, part: 0.7) } == 1)
    }

    @Test
    func `the date of a day at home turns with the glass, and that of a day on site at once`() {
        let few = Pose.resting(.attendance(.week))
        let marks = (0...100).map { dates(few.with(.week, few.week + Double($0) / 100)) }
        func date(_ text: String) -> [Mark] {
            marks.compactMap { $0.first { $0.label?.texts == [text] } }
        }
        let home = date("14").map { $0.tone == .ink ? 1 : $0.blend?.part ?? 0 }
        #expect(home.count == 101 && home.first == 1 && home.last == 0)
        #expect(zip(home, home.dropFirst()).allSatisfy { $0 >= $1 && $0 - $1 < 0.05 })
        let site = date("12")
        #expect(site.first?.tone == .siteText && site.last?.tone == .awayText)
        // Its date is light as long as the glass meets it.
        for (step, mark) in site.enumerated() {
            let scale = StripScale(few.with(.week, few.week + Double(step) / 100))
            let isMet = RunnerShape(on: scale).box.left < (mark.label?.room.right ?? 0)
            #expect(mark.tone == (isMet ? .siteText : .awayText) && mark.blend == nil)
        }
        // Beside the glass it turns once a third of the full tone is there.
        let turn = [0.42, 0.44]
            .map { month in
                let pose = few.with(.zoom, Self.zoom(forTone: month))
                return dates(pose).first { $0.label?.texts == ["19"] }?.tone
            }
        #expect(turn == [.awayText, .siteText])
    }

    @Test
    func `the dates come at the end of the way into the grid and go before a year is there`() {
        func seen(_ share: Double, zoom: Double = 1) -> Double {
            dates(.resting(.attendance(.month)).with(.share, share).with(.zoom, zoom))
                .map(\.opacity).max() ?? 0
        }
        #expect(seen(0.7) == 0 && seen(0) == 0 && seen(1) == 1)
        #expect(abs(seen(0.85) - 0.5) < 1e-9)
        #expect(dates(.resting(.attendance(.year))).isEmpty)
        let steps = (0...200).map { seen(1, zoom: Double($0) / 40) }
        #expect(zip(steps, steps.dropFirst()).allSatisfy { abs($0 - $1) < 0.05 })
        #expect(steps.first == 1 && steps.last == 0)
        // Two digits with a little space around them need a week of 24, and all is there at 31.
        let scale = StripScale(.resting())
        let widths = [24, 27.5, 31]
            .map { (seen(1, zoom: scale.zoom(forWidth: $0)) * 100).rounded() }
        #expect(widths == [0, 50, 100])
    }

    @Test
    func `no date is left while a calendar has the strip, nor beside a year`() {
        let month = Pose.resting(.attendance(.month))
        #expect(dates(month.with(.calendar, 1)).isEmpty)
        #expect(dates(month.with(.calendar, 0.25)).allSatisfy { $0.opacity == 0.75 })
        let zoom = StripScale(month).zoom(forWidth: 29)
        let way = month.with(.zoom, zoom)
        let last = dates(way.with(.lastWeek, Double(present))).map(\.opacity)
        let seen = 1 - way.year
        // The second half of them belongs to the week after the last one of the year.
        #expect(last.count == 6 && way.year > 0.05)
        #expect(zip(last.prefix(3), last.suffix(3)).allSatisfy { abs($0 * seen - $1) < 1e-9 })
    }

    @Test
    func `the dot of a day off makes room for the date of its work without a jump`() {
        func places(zoom: Double) -> (dot: Double, date: Double) {
            let scale = StripScale(.resting(.attendance(.month)).with(.zoom, zoom))
            let dot = column(present, on: scale).marks()
                .first { $0.dot?.top == scale.level(of: .tuesday) }?
                .dot
            let label = dates(scale.pose).first { $0.label?.texts == ["13"] }?.label
            let middle = scale.middle(of: present)
            return ((dot?.left ?? 0) - middle, (label?.room.left ?? middle) - middle)
        }
        #expect(places(zoom: 1).dot == -10 && places(zoom: 1).date == -3)
        #expect(places(zoom: 0).dot == -10 && places(zoom: 0).date == 6)
        #expect(places(zoom: 5) == (0, 0))
        let ways = (0...200).map { places(zoom: Double($0) / 40) }
        #expect(zip(ways, ways.dropFirst()).allSatisfy { abs($0.dot - $1.dot) < 0.5 })
    }

    /// Two digits of this size take up to 16.8 points.
    @Test(arguments: [320.0, 375, 402, 440, 1_024], [Period.Unit.week, .month])
    func `the dot of a day off and the date beside it fit into their week`(
        width: Double,
        unit: Period.Unit,
    ) {
        let pose = Pose.resting(.attendance(unit))
        let scale = StripScale(pose, width: width)
        let mark = dates(pose, width: width).first { $0.label?.texts == ["13"] }
        let dot = column(present, on: scale).marks()
            .first { $0.dot?.top == scale.level(of: .tuesday) }
        let room = mark?.label?.room ?? .zero
        #expect(mark?.opacity == 1 && mark?.label?.side == .leading && room.width >= 16.8)
        let edge = scale.middle(of: present) + scale.width / 2
        #expect(room.left + 16.8 <= edge + 1e-9)
        #expect((dot?.dot?.left ?? 0) + (dot?.radius ?? 0) < room.left)
        #expect((dot?.dot?.left ?? 0) - (dot?.radius ?? 0) > edge - scale.width)
    }

    @Test
    func `a day that may be off after all has its date and no dot`() {
        let days = WeekColumn(
            target: nil,
            days: week.days.map { day in
                WeekColumn.Entry(
                    weekday: day.weekday,
                    hours: day.hours,
                    kind: nil,
                    countsDaysOnSite: true,
                    isOff: false,
                    isCertain: false,
                )
            },
        )
        let scale = StripScale(.resting(.attendance(.month)))
        let nearness = Nearness(scale.pose, isOnGlass: false)
        let picture = ColumnPicture(
            column: days,
            number: present,
            scale: scale,
            nearness: nearness,
        )
        #expect(picture.marks().allSatisfy { $0.dot == nil })
    }
}

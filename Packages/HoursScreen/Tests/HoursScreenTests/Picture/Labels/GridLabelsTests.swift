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

    /// Returns the texts in the grid of the present week and the next one, beside the glass or in
    /// it.
    private func dates(_ pose: Pose, width: Double = 440, isOnGlass: Bool = false) -> [Mark] {
        let scale = StripScale(pose, width: width)
        let columns = [present, present + 1]
            .map { number in
                ColumnPicture(
                    column: week,
                    number: number,
                    scale: scale,
                    nearness: Nearness(pose, isOnGlass: isOnGlass),
                )
            }
        return GridLabels(
            scale: scale,
            texts: StripTexts(.none(on: today), .british),
            today: today,
        )
        .dates(in: columns)
    }

    private func letters(_ pose: Pose, width: Double = 440) -> [Mark] {
        let scale = StripScale(pose, width: width)
        return GridLabels(
            scale: scale,
            texts: StripTexts(.none(on: today), .british),
            today: today,
        )
        .letters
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
        let glass = dates(.resting(.attendance(.week)), isOnGlass: true)
        let tones = Dictionary(grouping: glass, by: \.tone).mapValues(\.count)
        #expect(tones == [.siteText: 2, .ink: 2, .soft: 2])
        let away = dates(.resting(.attendance(.week)))
        #expect(Set(away.map(\.tone)) == [.awayText, .soft] && away.allSatisfy { $0.blend == nil })
        // Beside the glass, the days of the month have nearly their full tone.
        let month = dates(.resting(.attendance(.month)))
        #expect(month.count { $0.tone == .siteText } == 2)
        #expect(month.count { $0.blend == Mark.Blend(tone: .ink, part: 0.7) } == 2)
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
    }

    @Test
    func `the dot of a day off makes room for the date of its work without a jump`() {
        func places(zoom: Double) -> (dot: Double, date: Double) {
            let pose = Pose.resting(.attendance(.month)).with(.zoom, zoom)
            let scale = StripScale(pose)
            let picture = ColumnPicture(
                column: week,
                number: present,
                scale: scale,
                nearness: Nearness(pose, isOnGlass: true),
            )
            let dot = picture.marks().first { $0.dot?.top == scale.level(of: .tuesday) }?.dot
            let label = dates(pose).first { $0.label?.texts == ["13"] }?.label
            let middle = scale.middle(of: present)
            return ((dot?.left ?? 0) - middle, (label?.room.left ?? middle) - middle)
        }
        let month = places(zoom: 1)
        #expect(abs(month.dot + 10) < 1e-9 && abs(month.date - 6) < 1e-9)
        #expect(places(zoom: 5) == (0, 0))
        let dots = (0...200).map { places(zoom: Double($0) / 40).dot }
        #expect(zip(dots, dots.dropFirst()).allSatisfy { abs($0 - $1) < 0.5 })
    }

    @Test
    func `the letters of the weekdays stand at the edge on the middles of their rows`() {
        let marks = letters(.resting(.attendance(.month)))
        #expect(texts(marks) == ["M", "T", "W", "T", "F"])
        let rows = Weekday.allCases.prefix(5).map(StripScale(.resting()).level)
        #expect(zip(marks, rows).allSatisfy { abs(($0.label?.room.level ?? 0) - $1) < 1e-9 })
        #expect(marks.allSatisfy { $0.label?.room.middle == 11 && $0.tone == .soft })
        #expect(letters(.resting(.attendance(.year))).allSatisfy { $0.label?.room.middle == 12 })
        let small = letters(.resting(.attendance(.year)), width: 375)
        #expect(small.allSatisfy { $0.label?.room.middle == 9 })
        #expect(letters(.resting()).isEmpty)
        #expect(letters(.resting().with(.share, 0.75)).allSatisfy { $0.opacity == 0.5 })
    }
}

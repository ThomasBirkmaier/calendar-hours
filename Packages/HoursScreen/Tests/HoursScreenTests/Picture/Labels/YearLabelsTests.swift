import HoursCore
import Testing

@testable import HoursScreen

/// The months below a whole year.
struct YearLabelsTests {
    private let today = Day(14, 10, 2_026)

    /// Returns the months that are seen, with what is known of them.
    private func labels(_ scale: StripScale, _ facts: Facts? = nil) -> [MonthLabel] {
        let texts = StripTexts(facts ?? .none(on: today), .british)
        return MonthLabels(scale: scale, texts: texts).labels()
    }

    /// Returns the names that are seen.
    private func names(_ scale: StripScale) -> [Mark] { labels(scale).map(\.name) }

    /// Returns the scale of a year at its first week.
    private func year(_ number: Int, width: Double = 440) -> StripScale {
        StripScale(.resting(.hours(.year), on: Day(4, 1, number)), width: width)
    }

    /// Three letters take up to 26 points.
    @Test(arguments: [320.0, 356, 375, 390, 393, 402, 420, 430, 440])
    func `in a year every month has a name, all of them in the same form`(width: Double) {
        for number in 2_026...2_036 {
            let scale = year(number, width: width)
            let labels = names(scale).compactMap(\.label)
            let forms = width > 400 ? [["Jan"], ["Feb"]] : [["J"], ["F"]]
            #expect(labels.count == 12 && labels.map(\.texts).prefix(2) == forms[...])
            #expect(labels.allSatisfy { $0.room.width > (width > 400 ? 28 : 21) })
            #expect(labels.allSatisfy { abs($0.foot - 608) < 1e-9 })
            for (index, label) in labels.enumerated() {
                // The name stands below the columns of its month.
                let first = Weeks.first(in: Period(.month, containing: Day(1, index + 1, number)))
                let next = Weeks.first(
                    in: Period(.month, containing: Day(1, index + 1, number)).advanced(by: 1)
                )
                let middle = (scale.middle(of: first) + scale.middle(of: next - 1)) / 2
                #expect(abs(label.room.middle - middle) < scale.width)
            }
        }
    }

    @Test(arguments: [320.0, 375, 393, 402, 440])
    func `the names of a year keep their form while its days open, and have room beside them`(
        width: Double
    ) {
        for share in stride(from: 0.0, through: 1, by: 0.1) {
            let pose = Pose.resting(.attendance(.year), on: Day(4, 1, 2_026)).with(.share, share)
            let labels = names(StripScale(pose, width: width)).compactMap(\.label)
            #expect(labels.first?.texts == [width > 400 ? "Jan" : "J"])
            #expect(labels.allSatisfy { $0.room.width > (width > 400 ? 26 : 20) })
        }
    }

    /// Three digits take up to 25.3 points, and up to 21.4 where they are smaller.
    @Test(
        arguments: [320.0, 340, 356, 375, 402, 440, 1_024],
        [Place.Open.hours(.year), .attendance(.year)],
    )
    func `in a year a figure with three digits fits on every screen`(
        width: Double,
        open: Place.Open,
    ) {
        var scenario = Scenario()
        for day in Day.weekdays where day.month == Month(9, of: 2_026) {
            scenario.addCommute(on: day)
            scenario.add("Project", on: day, at(9)..<at(17))
        }
        let texts = StripTexts(scenario.facts, .british)
        for step in 0...50 {
            let pose = Pose.resting(open).with(.zoom, 5 - Double(step) / 20)
            let scale = StripScale(pose, width: width)
            let figures = MonthLabels(scale: scale, texts: texts).labels()
                .compactMap(\.figure?.label)
            #expect(step > 0 || figures.count == 12)
            // Further away from the year, the strip has the names of its months.
            guard let first = figures.first else { return }
            let isSmall = first.style.size == 11
            #expect(figures.allSatisfy { abs($0.foot - 590) < 1e-9 })
            // The size does not change while the year comes.
            #expect(figures.allSatisfy { ($0.style.size == 11) == isSmall })
            #expect(isSmall == (width < 375))
            #expect(figures.contains { $0.texts.first?.count == 3 && $0.drawn != nil })
            // A space is left between two of them.
            #expect(figures.allSatisfy { $0.room.width - (isSmall ? 21.4 : 25.3) > 2 })
        }
    }

    @Test(arguments: [320.0, 390, 402, 440, 1_280])
    func `the names of a year keep their form while it comes`(width: Double) {
        let rest = names(year(2_026, width: width)).compactMap(\.label?.texts)
        for step in 0...100 {
            let pose = Pose.resting(.hours(.year), on: Day(4, 1, 2_026))
                .with(.zoom, 5 - Double(step) / 25)
            guard pose.year > 0.5 else { return }
            #expect(names(StripScale(pose, width: width)).compactMap(\.label?.texts) == rest)
        }
    }

    @Test
    func `on the way to another year each month goes as it leaves the strip`() {
        let first = Months.number(of: Month(1, of: 2_026))
        for step in 1..<100 {
            var pose = Pose.resting(.hours(.year), on: Day(4, 1, 2_026))
            let place = YearPlace(years: 2_026 + Double(step) / 100)
            (pose.firstWeek, pose.lastWeek) = (place.weeks.first, place.weeks.last)
            let labels = labels(StripScale(pose))
            // The months follow one after the other, from those of this year to those of the next.
            let months = labels.map(\.id)
            #expect(zip(months, months.dropFirst()).allSatisfy { $0 + 1 == $1 })
            #expect((12...13).contains(months.count) && (first...first + 12).contains(months[0]))
            #expect(labels.dropFirst().dropLast().allSatisfy { $0.name.opacity == 1 })
            let names = labels.compactMap(\.name.label?.room)
            #expect(zip(names, names.dropFirst()).allSatisfy { $0.right <= $1.left })
        }
    }

    @Test
    func `in a year the figures of the hours go before those of the days come`() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(9, 10, 2_026))
        let year = Pose.resting(.hours(.year))
        let seen = [0, 0.25, 0.5, 0.75, 1]
            .map { share in
                labels(StripScale(year.with(.share, share)), scenario.facts)
                    .compactMap(\.figure?.opacity).max()
            }
        #expect(seen == [1, 0.5, 0, 0.5, 1])
    }

    @Test
    func `in a year the hours or the rate of each month stand above its name`() {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(1, 9, 2_026)...Day(9, 10, 2_026))
        func figures(_ pose: Pose) -> [Mark] {
            labels(StripScale(pose), scenario.facts).compactMap(\.figure)
        }
        let year = Pose.resting(.hours(.year))
        let marks = figures(year)
        let texts = marks.compactMap(\.label?.texts.first)
        #expect(texts == Array(repeating: "–", count: 8) + ["166", "51", "–", "–"])
        #expect(marks.map(\.tone).firstIndex(of: .ink) == 9)
        #expect(marks[9].label?.style == Design.Label.read && marks[8].tone == .soft)
        let rooms = marks.compactMap(\.label?.room)
        let names = names(StripScale(year)).compactMap(\.label?.room.middle)
        #expect(zip(rooms, names).allSatisfy { abs($0.middle - $1) < 1e-9 })
        // The figure of the one is never pale beside that of the other.
        let days = [0.49, 0.51, 1].map { figures(year.with(.share, $0))[8].label?.texts.first }
        #expect(days == ["166", "64", "64"])
        #expect(figures(.resting(.hours(.month))).isEmpty)
    }
}

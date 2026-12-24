import HoursCore

extension Scenario {
    private static let titles = [
        "Focus", "Project meeting", "A very long title of an event", "1:1",
    ]

    /// Makes up the events of some weeks: days with none, one or many of them, on site or not, days
    /// off, nights, events of a minute and of a whole day, and here and there a weekend.
    static func invented(_ seed: Int, weeks: Int = 1) throws -> Self {
        var dice = Dice(seed + 5)
        var scenario = Self()
        try scenario.setTarget(Int.random(in: 0...45, using: &dice))
        let monday = Day(12, 10, 2_026)
        for number in 0..<(7 * weeks) {
            let day = monday.advanced(by: number)
            let isShown = day.weekday.isWorkingDay || Int.random(in: 0..<4, using: &dice) == 0
            guard isShown else { continue }
            scenario.addInventedWork(on: day, &dice)
            if Bool.random(using: &dice) { scenario.addCommute(on: day) }
            if Int.random(in: 0..<4, using: &dice) == 0 {
                scenario.addAllDay(["Hiking", "Moving to a flat"][number % 2], on: day...day)
            }
        }
        return scenario
    }

    private mutating func addInventedWork(on day: Day, _ dice: inout Dice) {
        let title = Self.titles.randomElement(using: &dice) ?? ""
        switch Int.random(in: 0..<10, using: &dice) {
        case 0: break
        case 1: add(title, on: day, at(0)..<at(24))
        case 2: add(title, on: day, at(22)..<at(30))
        case 3:
            for hour in 8..<18 { add(title, on: day, at(hour)..<at(hour, 40)) }
        case 4: add(title, on: day, at(9)..<at(9, 1))
        default:
            // Both parts of the day touch, or a short or a long break is between them.
            let gap = [0, 3, 45].randomElement(using: &dice) ?? 0
            let start = Int.random(in: at(6)...at(11), using: &dice)
            let noon = Int.random(in: 60...300, using: &dice) + start
            let end = Int.random(in: 1...300, using: &dice) + noon + gap
            add(title, on: day, start..<noon)
            add(title, on: day, (noon + gap)..<end)
        }
    }
}

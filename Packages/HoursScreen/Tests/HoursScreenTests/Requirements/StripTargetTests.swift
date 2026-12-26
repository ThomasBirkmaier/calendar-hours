import HoursCore
import Testing

@testable import HoursScreen

/// The weeks on the strip that miss their target hours, whichever length of time it frames.
struct StripTargetTests {
    private var scenario = Scenario()

    /// Whether the week of today has a line that its days do not hide: while it is read and while
    /// the next one is, in a few weeks, a month and a year.
    private var marks: Set<Bool> {
        let picture = scenario.picture
        let week = Weeks.number(of: scenario.today)
        let days = [scenario.today, scenario.today.advanced(by: 7)]
        let opens: [Place.Open?] = [nil, .hours(.month), .hours(.year)]
        let scales = days.flatMap { day in opens.map { scenario.scale($0, at: day) } }
        let looks = scales.flatMap { scale in
            [false, true]
                .map { isOnGlass in
                    picture.weeks(week...week, on: scale, isOnGlass: isOnGlass, isBent: true)
                        .map { $0.sharp(on: scale.pixels) }
                }
        }
        return Set(looks.map(hasLine))
    }

    /// Returns whether at least half of a line at a target is seen above the days.
    private func hasLine(_ marks: [Mark]) -> Bool {
        let place = marks.firstIndex { [.soft, .ink].contains($0.tone) && $0.weight != nil }
        guard let place, let line = marks[place].line.first?.top, marks[place].isSeen
        else { return false }
        return marks[place...].allSatisfy { $0.block?.top ?? .infinity >= line }
    }

    /// Plans the same hours on some days of this week, from Monday on.
    private mutating func work(_ hours: [Double]) {
        let monday = scenario.today.advanced(by: -2)
        for (day, length) in hours.enumerated() {
            let end = at(8) + Int(length * 60)
            scenario.add("Project", on: monday.advanced(by: day), at(8)..<end)
        }
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-c6zz] half an hour less than the target is marked`() throws {
        try scenario.setTarget(40)
        work([8, 8, 8, 8, 7.5])
        #expect(marks == [true])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-dh20] a week that just reaches its target is not`() throws {
        try scenario.setTarget(40)
        work([8, 8, 8, 8, 8])
        #expect(marks == [false])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-zpcn] a week over its target is not marked`() throws {
        try scenario.setTarget(40)
        work([8, 8, 9.5, 8, 8])
        #expect(marks == [false])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-g9sm] a day off lowers the target of a week`() throws {
        try scenario.setTarget(40)
        scenario.addAllDay("Hiking", on: scenario.today...scenario.today)
        work([8, 8, 0, 8, 8])
        #expect(marks == [false])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-dfmp] a week without any work is marked`() throws {
        try scenario.setTarget(40)
        scenario.add("Project", on: scenario.today.advanced(by: 7), at(8)..<at(16))
        #expect(marks == [true])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-f48k] a week that is off is not marked`() throws {
        try scenario.setTarget(40)
        let monday = scenario.today.advanced(by: -2)
        scenario.addAllDay("Hiking", on: monday...monday.advanced(by: 4))
        #expect(marks == [false])
    }

    @Test
    mutating func `[SR-eeae575c3348/AK-g8sv] a week without a target is not marked`() {
        work([8])
        #expect(marks == [false])
    }
}

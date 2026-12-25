import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The facts that the page is made of while changes of the settings lead the strip away, with an
/// app that keeps them as the documents say.
struct LastFactsTests {
    private static let weeks = [Day(5, 3, 2_026), Day(1, 5, 2_026)]
        .map { Period(.week, containing: $0) }
    private static let target = Journeys.target(30, from: Month(3, of: 2_026))
    private static let holiday = SettingsChange.title(
        TitleChange(title: EventTitle("May Day"), list: .holidays, isSelected: true)
    )

    private var scenario = Scenario()
    private var screen = Screen.on()
    /// What the newest reading knows, and what the page is made of.
    private var facts: (known: Facts, shown: Facts)

    init() throws {
        try scenario.setTarget(36)
        let mayDay = Day(1, 5, 2_026)
        scenario.addAllDay("May Day", on: mayDay...mayDay, in: Scenario.holidays)
        facts = (scenario.facts, scenario.facts)
        screen.take(.tap(.settings(nil)), at: start - 9)
    }

    /// Takes over what is known as soon as the figures no longer tell of what was known last.
    private mutating func renew(at moment: Date) {
        if !screen.tellsOfLastFacts(at: moment) { facts.shown = facts.known }
    }

    private mutating func change(_ change: SettingsChange, at moment: Date) throws {
        renew(at: moment)
        screen.show(change, in: scenario.settings, facts.known, at: moment)
        try scenario.apply(change)
        facts.known = scenario.facts
        renew(at: moment)
    }

    /// Returns the target hours of both weeks that the page tells of in some seconds, each pair
    /// once.
    private mutating func targets(from moment: Date, for seconds: Double) -> [[Double]] {
        stride(from: 0, to: seconds, by: frame)
            .reduce(into: []) { targets, time in
                renew(at: moment + time)
                let next = Self.weeks.map { week in
                    let hours = facts.shown.summary(of: week).content?.target ?? .zero
                    return (hours / .hours(1)).rounded()
                }
                if targets.last != next { targets.append(next) }
            }
    }

    @Test
    mutating func `a second change on the way does not replace what was known when it began`()
        throws
    {
        try change(Self.target, at: start)
        let first = targets(from: start, for: 0.2)
        try change(Self.holiday, at: start + 0.2)
        #expect(first == [[36, 36]])
        #expect(targets(from: start + 0.2, for: 5) == [[36, 36], [30, 24]])
    }

    @Test
    mutating func `a second change after the arrival leaves the first one on show`() throws {
        try change(Self.target, at: start)
        #expect(targets(from: start, for: 1) == [[36, 36], [30, 30]])
        try change(Self.holiday, at: start + 1)
        #expect(targets(from: start + 1, for: 5) == [[30, 30], [30, 24]])
    }
}

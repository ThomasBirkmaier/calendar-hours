import Foundation
import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns the home screen once the person has done some steps and everything rests.
    ///
    /// A tap without a step changes nothing. The reading follows the settings on show at once;
    /// `GoalQuestionTests` look at one that is still behind them.
    func home(after steps: [Step?], _ formats: Formats = .british) -> HomePage {
        var screen = Screen.on(today, settings)
        let facts = facts
        for step in steps.compactMap(\.self) {
            screen.take(step, at: start)
            let shown = ShownSettings(settings, memory, on: screen, facts, at: start)
            screen.follow(Facts(nil, by: shown.document, at: moment), at: start)
        }
        return home(on: screen, at: screen.restsFrom(at: start), facts, formats)
    }

    /// Returns the settings that a screen shows at a moment.
    func shown(on screen: Screen, at time: Date) -> ShownSettings {
        ShownSettings(settings, memory, on: screen, facts, at: time)
    }

    /// Returns the home screen at a moment, as the app makes it: the settings on show first, then
    /// the reading by these settings.
    func home(on screen: Screen, at time: Date, _ formats: Formats = .british) -> HomePage {
        home(on: screen, at: time, facts, formats)
    }

    private func home(
        on screen: Screen,
        at time: Date,
        _ facts: Facts,
        _ formats: Formats,
    ) -> HomePage {
        let shown = ShownSettings(settings, memory, on: screen, facts, at: time)
        guard shown.document != settings else {
            return HomePage(screen, at: time, shown, facts, formats)
        }
        var scenario = self
        scenario.settings = shown.document
        return HomePage(screen, at: time, shown, scenario.facts, formats)
    }

    /// Returns the other calendars on the home screen, once the person has done some steps.
    func others(after steps: Step?...) -> OtherCalendars? {
        home(after: steps).figures?.others
    }

    /// Adds an event of whole hours to a calendar without a role, which the device then holds.
    mutating func addOther(_ calendar: String, _ hours: Range<Int>, on day: Day) {
        if !calendars.contains(calendar) { calendars.append(calendar) }
        add("Event", on: day, at(hours.lowerBound)..<at(hours.upperBound), in: calendar)
    }
}

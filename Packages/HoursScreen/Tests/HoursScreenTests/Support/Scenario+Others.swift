import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Nine calendars without a role with their hours of 2026, the one with the most first.
    static let nine: [(name: String, minutes: Int)] = [
        ("Leisure", at(373, 48)), ("Study", at(132)), ("Errands", at(90)), ("Family", at(67, 30)),
        ("Volunteering", at(62)), ("Choir", at(60)), ("Garden", at(45)), ("Boat club", at(30)),
        ("Repairs", at(16)),
    ]

    /// A device with these nine calendars, each of which has an hour today and all others in June.
    static let withNineOthers: Self = {
        var scenario = Self()
        for (name, minutes) in nine {
            scenario.addOther(name, 18..<19, on: scenario.today)
            scenario.add(name, on: Day(1, 6, 2_026), 0..<(minutes - 60), in: name)
        }
        return scenario
    }()

    /// The calendars that the settings offer to leave out or to show again.
    var otherChoices: Slot<[CalendarChoice]> {
        CalendarsPage(ofOthers: settings, facts, .british).choices
    }

    /// The sentence about the other calendars, or nil when there is none.
    var sentenceOfOthers: String? { sentenceOfOthers(asking: nil) }

    /// Returns this sentence while a question is open.
    func sentenceOfOthers(asking question: Place.Question?) -> String? {
        settingsPage(asking: question).sentences.first { $0.id == .others }?.written
    }

    /// Returns the calendars that the settings offer in a state.
    func others(_ state: ChoiceState) -> [String] {
        otherChoices.content?.filter { $0.state == state }.map(\.name) ?? []
    }

    /// Taps some calendars on the page that asks which ones are shown.
    mutating func tapOthers(_ calendars: String...) throws {
        for calendar in calendars {
            let id = CalendarChoice.Identity.device(CalendarID(calendar))
            try apply(otherChoices.content?.first { $0.id == id }?.change)
        }
    }
}

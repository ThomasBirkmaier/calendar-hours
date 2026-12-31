import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what VoiceOver comes to at rest or once something has been opened.
    func elements(_ open: Place.Open? = nil) -> [SpokenHome.Element] {
        SpokenHome(home(after: [open.map(Step.tap)])).elements
    }

    /// Returns what it speaks before it comes to the month.
    func aboveMonth(_ open: Place.Open? = nil) -> [String] {
        elements(open).map(\.spoken).prefix { !$0.hasPrefix("October") }.map(\.self)
    }
}

extension SpokenHome {
    /// The other calendars and all that they have opened, up to the buttons.
    var calendars: [Element] {
        Array(
            figures.drop { element in
                switch element.tap {
                case .step(.tap(.others)), .step(.tap(.other)), .step(.tap(.work)): false
                default: true
                }
            }
        )
    }
}

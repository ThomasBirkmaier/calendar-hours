import Foundation
import HoursScreen

/// What is read in a window beside the figures: a week or a day of the strip, and an event.
///
/// Reading changes nothing on the screen. What a pointer reads goes as soon as the screen moves
/// below it, and comes again once this rests.
struct Pointing: Equatable {
    /// Where the pointer is, from the upper left corner of the strip, or nil beside it and while
    /// the window lies behind another one.
    var spot: Spot?
    /// Whether a button is down on the strip, where a hand moves the weeks and reads none.
    var isPressed = false
    /// The event below the pointer, or nil.
    var event: DayEvent?
    /// The questions of the settings that are read beside the picture, by what rests on them.
    var questions: [QuestionPointer: Place.Question] = [:]
    /// What the pointer reads on the strip, also while it comes or goes.
    private(set) var strip = PointerReading()
    /// The event that is read, below the pointer or chosen with a click, also while it comes or
    /// goes.
    private(set) var events = EventFade()
    /// The light on the picture while the settings are read.
    private(set) var light = SettingsLight()

    /// Reads what the pointer lies over on a screen at a moment.
    mutating func read(_ screen: Screen, at moment: Date) {
        // Something that has just set off has no speed yet, so the end of its way is what counts.
        let isAtRest = screen.restsFrom(at: moment) <= moment
        let place = isAtRest && !isPressed ? spot : nil
        strip.read(place.flatMap { screen.pointed(at: $0, moment) }, at: moment)
        events.read((isAtRest ? event : nil) ?? screen.place.event, at: moment)
        // The light follows also while something moves, because the strip goes to what an answer
        // changes.
        let question = QuestionPointer.allCases.lazy.compactMap { questions[$0] }.first
        light.read(question, on: screen, at: moment)
    }

    /// Lights the whole picture for a while, because an answer changes it.
    mutating func answer(at moment: Date) { light.answer(at: moment) }

    /// Returns when all of it has come or gone, or the distant past when nothing changes at a
    /// moment.
    func restsFrom(at moment: Date) -> Date {
        max(
            strip.restsFrom(at: moment),
            events.restsFrom(at: moment),
            light.restsFrom(at: moment),
        )
    }
}

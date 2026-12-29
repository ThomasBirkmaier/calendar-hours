import Foundation
import HoursScreen

extension Session {
    /// Follows a pointer over the events above the strip.
    ///
    /// - Parameter event: The one below it, or nil.
    func point(at event: DayEvent?) {
        point { $0.event = event }
    }

    /// Reads a question of the settings beside the picture, whose light follows.
    ///
    /// - Parameters:
    ///   - question: The one on which something rests, or nil once nothing does.
    ///   - pointer: What rests there.
    func read(_ question: Place.Question?, by pointer: QuestionPointer) {
        point { $0.questions[pointer] = question }
    }

    /// Returns the light in which the picture is seen at a moment.
    func light(at moment: Date, hasMoreContrast: Bool) -> Light {
        let light = pointing.light.light(at: moment)
        return hasMoreContrast ? light.withMoreContrast() : light
    }
}

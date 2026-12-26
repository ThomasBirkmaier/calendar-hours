import HoursCore
import HoursScreen

extension Session {
    /// Follows a pointer over the strip.
    ///
    /// - Parameter spot: Where it is, from the upper left corner of the strip, or nil once it has
    ///   left or its window lies behind another one.
    func point(at spot: Spot?) {
        point { $0.spot = spot }
    }

    /// Follows the button of a pointer on the strip.
    ///
    /// - Parameter isDown: Whether it is down.
    func press(_ isDown: Bool) {
        point { $0.isPressed = isDown }
    }

    /// Follows a pointer over the events above the strip.
    ///
    /// - Parameter event: The one below it, or nil.
    func point(at event: DayEvent?) {
        point { $0.event = event }
    }
}

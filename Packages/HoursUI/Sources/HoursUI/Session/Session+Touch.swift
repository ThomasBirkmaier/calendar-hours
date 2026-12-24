import HoursScreen

extension Session {
    /// Follows the scroll view of the strip.
    func scroll(_ scroll: Scroll) {
        change { $0.scroll(scroll, at: $1) }
    }

    /// Goes to the week at a point of the strip, unless the touch only stopped the strip.
    func tapStrip(at point: Double) {
        change { screen, moment in
            guard let week = screen.tappedWeek(at: point, moment) else { return }
            screen.take(.visit(week: week), at: moment)
        }
    }

    /// Follows two fingers that zoom the strip.
    func pinch(_ pinch: Pinch) {
        change { $0.pinch(pinch, at: $1) }
    }

    /// Follows a finger above the strip.
    func drag(_ drag: Drag) {
        change { $0.drag(drag, at: $1) }
    }

    /// Does what the person asks for.
    func take(_ step: Step) {
        change { $0.take(step, at: $1) }
    }

    /// Takes over the space, the size of the text and whether the person wants less motion.
    func adapt(to room: Room, reducesMotion: Bool) {
        change { screen, _ in
            screen.room = room
            screen.reducesMotion = reducesMotion
        }
    }
}

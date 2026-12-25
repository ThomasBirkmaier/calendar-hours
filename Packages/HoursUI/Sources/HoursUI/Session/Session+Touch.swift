import HoursScreen

extension Session {
    /// Follows the scroll view of the strip.
    func scroll(_ scroll: Scroll) {
        change { screen, moment in
            screen.scroll(scroll, at: moment)
            self.hold.follow(scroll, week: screen.pose(at: moment).week, at: moment)
        }
    }

    /// Does what a tap at a point of the strip asks for, unless it only stopped the strip.
    ///
    /// - Parameter point: The point from the upper left corner of the strip.
    func tapStrip(at point: Spot) {
        let spot = Spot(left: point.left, top: stripTop + point.top)
        move { screen, moment in
            guard let step = screen.tappedStep(at: spot, moment) else { return }
            screen.take(step, at: moment)
        }
    }

    /// Follows two fingers that zoom the strip.
    func pinch(_ pinch: Pinch) {
        hold.follow(pinch)
        // What a hand moves goes on evenly, whatever the person wants.
        if pinch.isHeld {
            change { $0.pinch(pinch, at: $1) }
        } else {
            move { $0.pinch(pinch, at: $1) }
        }
    }

    /// Follows a finger above the strip.
    func drag(_ drag: Drag) {
        hold.follow(drag)
        if drag.isHeld {
            change { $0.drag(drag, at: $1) }
        } else {
            move { $0.drag(drag, at: $1) }
        }
    }

    /// Does what the person asks for.
    func take(_ step: Step) {
        move { $0.take(step, at: $1) }
    }

    /// Takes over the space, the size of the text and whether the person wants less motion.
    func adapt(to room: Room, reducesMotion: Bool) {
        change { screen, _ in
            screen.room = room
            screen.reducesMotion = reducesMotion
        }
    }
}

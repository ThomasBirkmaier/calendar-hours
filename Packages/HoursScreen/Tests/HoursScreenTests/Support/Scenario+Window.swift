import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns a window once the person has done some steps and everything rests.
    func screen(in room: Room, after steps: [Step]) -> Screen {
        var screen = Screen.on(today, settings)
        screen.adapt(to: room, at: start)
        for step in steps { screen.take(step, at: start) }
        return screen
    }

    /// Returns the days of the week in this window with their texts.
    func rows(in room: Room, after steps: [Step]) -> [DayRow] {
        let screen = screen(in: room, after: steps)
        let page = home(on: screen, at: screen.restsFrom(at: start))
        return page.figures?.week.days.content ?? []
    }

    /// Returns what is seen of the week in a pose, with all weeks that have been read.
    func drawing(_ pose: Pose, in room: Room) -> WeekDrawing { drawings(in: room)(pose) }

    /// Returns what draws the week in one pose after the other.
    func drawings(in room: Room) -> (Pose) -> WeekDrawing {
        let picture = WeekPicture(above: StripPicture(facts, .british))
        return { picture.drawing($0, in: room, nil, width: Ruler.width(of:_:)) }
    }

    /// Returns what is seen of this week in a window at rest with something open.
    func window(_ room: Room, _ open: Place.Open? = nil) -> WeekDrawing {
        drawing(.resting(open, on: today, in: room.arrangement), in: room)
    }
}

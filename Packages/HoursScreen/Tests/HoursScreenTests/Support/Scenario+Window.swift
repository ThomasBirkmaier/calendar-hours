import HoursCore

@testable import HoursScreen

extension Scenario {
    /// Returns what is seen of the week in a pose, with all weeks that have been read.
    func drawing(_ pose: Pose, in room: Room) -> WeekDrawing {
        WeekPicture(above: StripPicture(facts, .british))
            .drawing(pose, in: room, nil, width: Ruler.width(of:_:))
    }

    /// Returns what is seen of this week in a window at rest with something open.
    func window(_ room: Room, _ open: Place.Open? = nil) -> WeekDrawing {
        drawing(.resting(open, on: today, in: room.arrangement), in: room)
    }
}

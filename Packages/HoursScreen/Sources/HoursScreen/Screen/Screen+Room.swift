public import Foundation

extension Screen {
    /// Takes over the space, which changes with the window and with the size of the text.
    ///
    /// All places inside an arrangement follow it at once. Another arrangement comes in the way of
    /// an open week, also while the edge of the window is held, and only the first size that a
    /// window has is there at once. What is open stays so, and the strip keeps its week.
    public mutating func adapt(to room: Room, at moment: Date) {
        let last = self.room
        self.room = room.following(last)
        guard self.room.arrangement != last.arrangement else { return }
        // A finger, the pages of the calendars, the events of a day and the one that is read
        // belong to an arrangement.
        grip = nil
        turnListBack()
        if self.room.arrangement.isWide { place.hideDay() } else { place.event = nil }
        if last.size.width == 0 {
            for part in [Pose.Part.page, .sheet] { motion.hold(part, at: rest[part]) }
        }
        settle(at: moment)
    }
}

import Foundation
import HoursScreen

extension Session {
    /// Returns everything of the week above the strip at a moment.
    ///
    /// - Parameters:
    ///   - moment: The moment that the frame shows.
    ///   - note: What the page of the week says below its line then.
    /// - Returns: The marks and the places of the texts.
    func week(at moment: Date, _ note: WeekPage.Note?) -> WeekDrawing {
        let (pose, widths) = (screen.pose(at: moment), widths)
        return weeks.picture(at: pose.week)
            .drawing(pose, in: screen.room, note, width: widths.width(of:in:))
    }

    /// Returns the frames around what is open above the strip at a moment.
    func frames(at moment: Date) -> [Mark] {
        screen.room.frames(screen.pose(at: moment))
    }
}

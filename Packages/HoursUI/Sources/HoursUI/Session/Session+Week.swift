import Foundation
import HoursCore
import HoursDevice
import HoursScreen

extension Session {
    /// Returns everything of the week above the strip at a moment.
    ///
    /// - Parameters:
    ///   - moment: The moment that the frame shows.
    ///   - note: What the page of the week says below its line then.
    ///   - light: The light in which it is seen.
    /// - Returns: The marks and the places of the texts.
    func week(at moment: Date, _ note: WeekPage.Note?, in light: Light) -> WeekDrawing {
        let (pose, widths) = (screen.pose(at: moment), widths)
        return weekPicture.lit(by: light)
            .telling(model.time)
            .drawing(
                pose,
                in: screen.room,
                note,
                reading: pointing.events.reading(at: moment),
                width: widths.width(of:in:),
            )
    }

    /// Returns the rows of an opened week that take a finger, or a click on their events where the
    /// days always stand.
    ///
    /// A day does as soon as it can be read in its row. None does while the week closes, because
    /// all rows go back to the same line, or while the strip still runs to another week, because
    /// a tap would lead back to the one that passes. Beside the settings the days of a sheet take
    /// a click as ever, and those of a page have given way to the text.
    func days(in week: WeekDrawing) -> [DayPlace] {
        guard screen.room.arrangement.isWide || screen.open == .hours(.week) else { return [] }
        let goal = Period(.week, containing: screen.place.day)
        return week.rows.filter { row in
            goal.days.contains(row.id) && row.weekday.opacity > 1.0.half
        }
    }

    /// Returns the line between two leaves above the strip, the one at the edge of the settings and
    /// the frames around what is open there at a moment.
    func frames(at moment: Date) -> [Mark] {
        let (room, pose) = (screen.room, screen.pose(at: moment))
        return [room.index(pose), room.curtain(pose)].compactMap(\.self) + room.frames(pose)
    }
}

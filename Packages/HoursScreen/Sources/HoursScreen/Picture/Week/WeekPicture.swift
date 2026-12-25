public import HoursCore

/// Draws the week above the strip: a line of its days, which open into rows with their events.
///
/// It knows no time. All that moves follows from the pose, so a finger can stop and turn round
/// everywhere, and between two weeks the picture is a mix of both.
public struct WeekPicture: Sendable {
    private let weeks: [Int: WeekTimes]
    private let today: Day
    private let mostHours: Double
    /// How the hours of the day are written.
    private let clock: [String]

    /// Creates the picture.
    ///
    /// - Parameters:
    ///   - weeks: The weeks by their numbers. A week that is missing has not been read yet.
    ///   - strip: The strip below it with the same weeks, whose scale is also that of the line.
    ///   - formats: How the device writes times of day.
    public init(_ weeks: [Int: WeekTimes], above strip: StripPicture, formats: Formats) {
        self.weeks = weeks
        today = strip.today
        mostHours = strip.mostHours
        clock = formats.wholeHours
    }

    /// Draws everything of the week above the strip at one moment.
    ///
    /// - Parameters:
    ///   - pose: The state of the picture.
    ///   - room: The space of the screen.
    ///   - note: What the page of the week under the cursor says below the line.
    ///   - width: Returns the width of a text on one line. It is asked for the same few texts in
    ///     each frame, so it is worth keeping them.
    /// - Returns: The drawing, which is empty where the text is so large that the screen is a list.
    public func drawing(
        _ pose: Pose,
        in room: Room,
        _ note: WeekPage.Note?,
        width: @escaping (String, TextStyle) -> Double,
    ) -> WeekDrawing {
        guard room.fits else { return WeekDrawing(marks: [], rows: [], note: nil) }
        let space = WeekSpace(pose, in: room)
        let ruler = Ruler(text: room.text, width: width)
        let change = WeekChange(at: pose.week)
        let number = Int(pose.week.rounded(.down))
        let atRest = { (week: WeekTimes) in
            WeekAtRest(week, in: room, most: mostHours, clock, ruler)
        }
        let last = weeks[number].map(atRest)
        // At rest on a week, nothing of the next one is seen.
        let next = change.part > 0 ? weeks[number + 1].map(atRest) : nil
        let place = note.flatMap { NotePlace($0, last, next, change, in: space, ruler) }
        guard let week = WeekMix(last, next, change) else {
            return WeekDrawing(marks: [], rows: [], note: place)
        }
        let scene = WeekScene(week, in: space)
        let distance = abs(pose.week - Double(Weeks.number(of: today)))
        let marks = scene.marks(today: today.weekday, distance)
        return WeekDrawing(
            marks: marks.filter(\.isSeen).map { $0.sharp(on: room.pixels) },
            rows: weeks[pose.nearestWeek].map { scene.rows($0, today: today) } ?? [],
            note: place,
        )
    }
}

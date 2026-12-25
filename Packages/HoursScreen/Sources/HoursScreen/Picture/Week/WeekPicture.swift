import HoursCore

/// Draws the week above the strip: a line of its days, which open into rows with their events.
///
/// It knows no time. All that moves follows from the pose, so a finger can stop and turn round
/// everywhere, and between two weeks the picture is a mix of both.
///
/// It is made from the strip below it. So both always show the same hours, also on the way to those
/// of another reading, and beside days on site the line of the days has the scale of the strip.
/// Only on a way of the strip that no hand has begun the line shows another week: the one that the
/// figures tell of.
public struct WeekPicture: Sendable {
    private let strip: StripPicture
    /// How the hours of the day are written.
    private let clock: [String]

    /// Creates the picture above a strip.
    public init(above strip: StripPicture) {
        self.strip = strip
        clock = strip.texts.formats.wholeHours
    }

    /// Draws everything of the week above the strip at one moment.
    ///
    /// - Parameters:
    ///   - pose: The state of the picture.
    ///   - room: The space of the screen.
    ///   - note: What the page of the week says below the line, which is of the same week as it.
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
        let change = WeekChange(at: pose.toldWeek)
        let number = Int(pose.toldWeek.rounded(.down))
        let atRest = { (times: WeekTimes?, number: Int) in
            strip.steps(of: number, in: pose)
                .flatMap { steps in
                    times.map { WeekAtRest($0, after: steps, in: space, clock, ruler) }
                }
        }
        let earlier = strip.times(of: number, in: pose)
        // At rest on a week, nothing of the next one is seen.
        let later = change.part > 0 ? strip.times(of: number + 1, in: pose) : nil
        let (last, next) = (atRest(earlier, number), atRest(later, number + 1))
        let place = note.flatMap { NotePlace($0, last, next, change, in: space, ruler) }
        guard let week = WeekMix(last, next, change) else {
            return WeekDrawing(marks: [], rows: [], note: place)
        }
        let read = Int(pose.toldWeek.rounded()) == number ? earlier : later
        let scene = WeekScene(week, in: space)
        let distance = abs(pose.toldWeek - Double(strip.present))
        let marks = scene.marks(today: strip.today.weekday, distance)
        return WeekDrawing(
            marks: marks.filter(\.isSeen).map { $0.sharp(on: room.pixels) },
            rows: read.map { scene.rows($0, today: strip.today) } ?? [],
            note: place,
        )
    }
}

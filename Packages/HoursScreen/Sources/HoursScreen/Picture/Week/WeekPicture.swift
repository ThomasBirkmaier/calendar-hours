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
    /// The light in which it is seen.
    private var light = Light.full

    /// Creates the picture above a strip.
    public init(above strip: StripPicture) {
        self.strip = strip
        clock = strip.texts.formats.wholeHours
    }

    /// Returns the picture as it is seen in a light.
    ///
    /// The texts of the days are views of their own, so their light is that of the views.
    public func lit(by light: Light) -> Self {
        var picture = self
        picture.light = light
        return picture
    }

    /// Draws everything of the week above the strip at one moment.
    ///
    /// - Parameters:
    ///   - pose: The state of the picture.
    ///   - room: The space of the screen.
    ///   - note: What the page of the week says below the line, which is of the same week as it.
    ///   - reading: The event whose times are read, or nil. In the column none is.
    ///   - width: Returns the width of a text on one line. It is asked for the same few texts in
    ///     each frame, so it is worth keeping them.
    /// - Returns: The drawing, which is empty where the text is so large that the screen is a list.
    public func drawing(
        _ pose: Pose,
        in room: Room,
        _ note: WeekPage.Note?,
        reading: EventReading?,
        width: @escaping (String, TextStyle) -> Double,
    ) -> WeekDrawing {
        guard room.fits else { return WeekDrawing(marks: [], rows: [], note: nil) }
        let space = WeekSpace(pose, in: room)
        let ruler = Ruler(text: room.text, width: width)
        let change = WeekChange(at: pose.toldWeek)
        let pairs = pose.rowSources.map { source in
            WeekPair(of: source, above: strip, in: space, clock, ruler)
        }
        // The note is always that of the work, which is the first of them.
        let place = note.flatMap { note in
            NotePlace(note, pairs[0].last, pairs[0].next, change, in: space, ruler)
        }
        guard let week = WeekMix(pairs, change, in: space) else {
            return WeekDrawing(marks: [], rows: [], note: place)
        }
        let shown = pairs.first { $0.source == space.source }
        let formats = strip.texts.formats
        let event = shown.flatMap { pair in
            reading.flatMap { ReadEvent($0, in: pair, change, space, formats, clock, ruler) }
        }
        let scene = WeekScene(week, reading: event, in: space)
        let distance = abs(pose.toldWeek - Double(strip.present))
        let marks = scene.marks(today: strip.today.weekday, distance, light)
        return WeekDrawing(
            marks: marks.filter(\.isSeen).map { $0.sharp(on: room.pixels) },
            rows: shown?.read.map { scene.rows($0, today: strip.today) } ?? [],
            note: place,
        )
    }
}

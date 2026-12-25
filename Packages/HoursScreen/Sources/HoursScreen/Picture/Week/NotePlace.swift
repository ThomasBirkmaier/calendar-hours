/// Where the note of a week stands: below the line of the week, or above its days while it is open.
///
/// In a wide window, where the days always stand, a cause has its place beside the figure of the
/// week. There the words of a week without events stand where the difference would, whose place
/// only the view knows.
public struct NotePlace: Hashable, Sendable {
    /// A text of the note, which is cut or goes on in another line where its room ends.
    public struct Text: Hashable, Sendable {
        /// Where its first line stands.
        public let place: TextAnchor
        /// The room for a line of it.
        public let width: Double
        /// How many lines it has at most.
        public let lines: Int
    }

    /// The framed word at the end of the row of a cause, or below its text in a wide window, which
    /// leads to what is missing.
    public struct Word: Hashable, Sendable {
        /// Where it stands.
        public let place: TextAnchor
        /// The line around it.
        public let frame: Box
        /// What a finger has to hit.
        public let box: Box
    }

    /// Which of the lines with reasons for days off fits, or of the titles of a cause, or 0 for
    /// another note.
    public let line: Int
    /// The places of the reasons in this line and then of the number of the others, or the place of
    /// the only text of another note.
    public let texts: [Text]
    /// The word beside a cause, or nil for another note.
    public let word: Word?
}

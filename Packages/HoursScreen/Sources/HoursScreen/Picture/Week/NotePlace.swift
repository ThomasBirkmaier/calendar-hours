/// Where the note of a week stands: below the line of the week, or above its days while it is open.
public struct NotePlace: Hashable, Sendable {
    /// A text of the note, which is cut or goes on in another line where its room ends.
    public struct Text: Hashable, Sendable {
        /// Where its first line stands.
        public let place: TextAnchor
        /// The room for a line of it.
        public let width: Double
    }

    /// Which of the lines with reasons for days off fits, or 0 for another note.
    public let line: Int
    /// The places of the reasons in this line and then of the number of the others, or the place of
    /// the only text of another note.
    public let texts: [Text]
}

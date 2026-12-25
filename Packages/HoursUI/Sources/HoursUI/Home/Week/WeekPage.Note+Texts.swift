import HoursScreen

extension WeekPage.Note {
    /// Returns the texts for the places that the picture has for the note.
    ///
    /// The row of a cause has a view of its own, because a word in it can be tapped.
    ///
    /// - Parameter line: Which of the lines with reasons for days off fits.
    /// - Returns: The reasons of this line and then the number of the others, or the words of an
    ///   empty week.
    func texts(in line: Int) -> [String] {
        switch self {
        case .daysOff(let lines):
            lines[line].daysOff.map(\.reason.title) + [lines[line].rest?.text].compactMap(\.self)
        case .empty(let text): [text]
        case .cause: []
        }
    }
}

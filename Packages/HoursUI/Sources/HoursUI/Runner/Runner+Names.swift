import HoursScreen

extension Runner {
    /// The room of a text, or nil for every other form.
    private static func room(of mark: Mark) -> Box? {
        if case .label(let label) = mark.form { label.room } else { nil }
    }

    /// Returns the names of the months that the glass can cover.
    ///
    /// They stand lower than the dates. Where there are no dates, as in a year, the glass ends
    /// above them.
    ///
    /// - Parameter marks: Everything that is drawn beside the glass.
    /// - Returns: The marks among them that are such names.
    func names(among marks: [Mark]) -> [Mark] {
        guard let dates = labels.compactMap(Self.room).first else { return [] }
        return marks.filter { mark in
            guard let room = Self.room(of: mark) else { return false }
            let meets = room.left < box.left + box.width && room.left + room.width > box.left
            return meets && room.top > dates.top
        }
    }
}

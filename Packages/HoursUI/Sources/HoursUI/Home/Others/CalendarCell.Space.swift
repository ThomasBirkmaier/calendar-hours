import HoursScreen

extension CalendarCell {
    /// The room for the dot of a calendar in front of its name, which is alike in all places.
    struct Space: Equatable {
        /// The width and the height of the dot.
        let dot: Double
        /// From the edge of the place, where the dot begins, to the name.
        let name: Double

        /// Asks a screen for it by any place that begins where a dot does.
        init(in cell: Box, on room: Room) {
            dot = room.calendarDot(in: cell).width
            name = room.calendarText(in: cell).left - cell.left
        }
    }
}

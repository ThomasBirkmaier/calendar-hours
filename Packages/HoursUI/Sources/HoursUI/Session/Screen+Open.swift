import HoursScreen

extension Screen {
    /// What is open as it is read in the arrangement of the window, or nil at rest in the column.
    var open: Place.Open? { place.open(in: room.arrangement) }
}

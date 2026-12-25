import HoursScreen

/// Which figure has the frame of what is open, and how it came there.
struct FrameTrail: Equatable {
    /// The step of the figure that is open, or of the last one, whose frame can still be seen while
    /// it closes.
    private(set) var figure: Step?
    /// Whether the figure is open.
    private(set) var isOpen = false
    /// Whether the frame came from another figure that was open, so that it travels.
    private(set) var travels = false

    /// Returns the trail once a figure is open, or nothing any more.
    func followed(by open: Step?) -> Self {
        guard open != (isOpen ? figure : nil) else { return self }
        var next = self
        next.travels = isOpen && open != nil
        next.isOpen = open != nil
        next.figure = open ?? figure
        return next
    }
}

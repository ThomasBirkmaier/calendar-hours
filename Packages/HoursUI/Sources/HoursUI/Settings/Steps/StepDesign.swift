/// The numbers of the buttons that change a figure: lengths in points, times in seconds.
enum StepDesign {
    /// The box of a button.
    static let box = 44.0
    /// The room for the figure between two buttons.
    static let figure = 56.0
    /// The length of a line in an icon, its height in a chevron, and the width of the line.
    static let sign = 10.5
    static let chevron = 9.0
    static let line = 1.6
    /// The two lines of the cross.
    static let cross = 7.0
    static let crossLine = 1.3
    /// What is left of a button that can do nothing.
    static let weak = 0.25
    /// How far the first chevron stands over the left edge, and the cross over the right one.
    static let left = 14.0
    static let right = 8.0
    /// The least room for a month between its chevrons.
    static let month = 74.0
    /// When a held button begins to run, and the time from one step to the next.
    static let delay = 0.4
    static let pace = 0.09
}

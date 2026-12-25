/// The block of a day in a column, in the grid or on its way from one to the other.
struct DayBlock {
    /// The day.
    let entry: WeekColumn.Entry
    /// Where the block is.
    let box: Box
    /// How it looks.
    let mark: Mark
}

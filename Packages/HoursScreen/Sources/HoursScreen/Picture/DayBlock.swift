/// The block of a day in a column, in the grid or on its way from one to the other.
struct DayBlock {
    /// The day.
    let entry: WeekColumn.Entry
    /// Where the block is.
    let box: Box
    /// How much of it is seen, from 0 to 1.
    let opacity: Double
    /// How it looks, in both forms while the day turns from home to on site.
    let marks: [Mark]
}

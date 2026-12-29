import HoursScreen

/// The sizes of the settings that a pointer needs smaller than a finger, in points.
struct SettingsSizes: Hashable {
    /// The size of a sentence, and the height of the line that introduces them.
    let sentence: Double
    let introduction: Double
    /// The least heights of a choice, of a holiday and of a target or the goal.
    let choice: Double
    let holiday: Double
    let target: Double
    /// The size of the name of a choice, of what speaks for it and of a note below it.
    let name: Double
    let evidence: Double
    let note: Double
    /// The size of the name of a holiday.
    let nameOfHoliday: Double
    /// The box of a holiday, and how round it is.
    let box: Double
    let corner: Double
    /// The box of a small button, and the height of the cross in it.
    let button: Double
    let cross: Double
    /// The height of the last line, whose words are as large as what speaks for a choice.
    let links: Double
    /// How far the first chevron stands over the left edge, and the cross over the right one.
    let left: Double
    let right: Double
    /// How large all other small signs are, as a part of what a finger gets.
    let signs: Double

    /// How large the letters of a choice are, as a part of what a finger gets.
    var letters: Double { name / Self.touch.name }

    /// Returns the sizes in a room: in a window for a pointer, and on a screen for a finger.
    static func sizes(in room: Room) -> Self { room.hasTitleBar ? .pointer : .touch }

    /// Returns the size of a sign that has one of its own here.
    ///
    /// - Parameters:
    ///   - size: The size as it stands here.
    ///   - signs: How large the signs are now, as a part of what a finger gets by default.
    /// - Returns: The size, larger with large text.
    func sign(of size: Double, _ signs: Double) -> Double { size * signs / self.signs }

    /// Returns the height of a row, which is never lower than a choice.
    func box(_ height: Double, _ scale: Double) -> Double {
        max(height * scale, choice)
    }
}

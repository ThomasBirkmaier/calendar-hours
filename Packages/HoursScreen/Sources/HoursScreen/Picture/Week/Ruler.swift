import Foundation

/// Tells how wide texts are.
///
/// Only the view knows the font. So it hands over the widths, and all that follows from them is
/// decided here.
struct Ruler {
    /// How much larger than by default the device shows text.
    let text: Double
    /// Returns the width of a text on one line.
    let width: (String, TextStyle) -> Double

    /// Returns a text with its width.
    func measured(_ text: String, _ style: TextStyle) -> MeasuredText {
        MeasuredText(text: text, width: width(text, style.grown(by: self.text)))
    }

    /// Returns the first of ever shorter forms of a text that has a place, or nil when all are too
    /// long.
    func first(of forms: [String], _ style: TextStyle, in room: Double) -> MeasuredText? {
        forms.lazy.map { measured($0, style) }.first { $0.width <= room }
    }

    /// Returns the name of a calendar whose events the days show, cut when it is too long.
    func calendar(_ name: String) -> MeasuredText? {
        let (style, room) = (Design.StandingDay.calendar, Design.StandingDay.calendarWidth)
        return first(of: [name], style, in: room) ?? cut(name, before: "", style, in: room)
    }

    /// Cuts a text where its room ends.
    ///
    /// - Parameters:
    ///   - text: The text, of which a part is left out.
    ///   - ending: What stands behind the dots.
    ///   - style: How it is written.
    ///   - room: The room for all of it.
    /// - Returns: The text with three dots at its end, or nil when not even its first letter has
    ///   room.
    func cut(
        _ text: String,
        before ending: String,
        _ style: TextStyle,
        in room: Double,
    ) -> MeasuredText? {
        // How many letters surely have room, and how many surely not.
        var (most, tooMany) = (0, text.count)
        var cut: MeasuredText?
        while tooMany - most > 1 {
            let count = Int(Double(most + tooMany).half)
            let start = text.prefix(count).trimmingCharacters(in: .whitespaces)
            let form = measured(Wording.cut(start) + ending, style)
            if form.width <= room { (most, cut) = (count, form) } else { tooMany = count }
        }
        return cut
    }
}

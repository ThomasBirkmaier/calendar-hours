/// Where the sentences and the open question stand in the text of the settings, and how far the
/// text scrolls for them.
struct SettingsGeometry: Equatable {
    private typealias Design = SettingsDesign.Text

    /// The height of the area in which the text scrolls, or its most height.
    let area: Double
    /// Whether the area is only as high as the text, up to its most height, as in a window of its
    /// own.
    let fitsText: Bool
    /// How much larger than by default the device shows text.
    let text: Double
    /// The height of a sentence.
    ///
    /// All of them fit into the area as long as no question is open.
    let line: Double
    /// How large the sentences and their questions are by default.
    let sizes: SettingsSizes

    /// The least height of the text, so that a tap below it still counts for it.
    var least: Double { fitsText ? 0 : area }

    /// Returns the height of the area for a text of a height.
    func height(for text: Double) -> Double { fitsText ? min(text, area) : area }

    /// Returns the height that a text keeps while a question in it moves.
    ///
    /// - Parameter text: The height of the text with the whole question.
    /// - Returns: The same height, or 0 when the area grows with the text, so that it need not
    ///   scroll.
    func room(for text: Double) -> Double { fitsText && text <= area ? 0 : text }

    /// Returns the upper edge of a sentence in the text while no other question is open.
    ///
    /// - Parameters:
    ///   - place: Which one it is, from the top to the bottom.
    ///   - isIntroduced: Whether an introduction stands above the sentences.
    /// - Returns: The way from the top of the text, in points.
    func top(of place: Int, isIntroduced: Bool) -> Double {
        (isIntroduced ? sizes.introduction * text : 0) + line * Double(place)
    }

    /// Returns the height of the whole text while no question is open, with the line that ends it.
    ///
    /// - Parameters:
    ///   - sentences: How many there are.
    ///   - isIntroduced: Whether an introduction stands above them.
    /// - Returns: The height in points.
    func height(of sentences: Int, isIntroduced: Bool) -> Double {
        top(of: sentences, isIntroduced: isIntroduced) + sizes.links * text
    }

    /// Returns how far the text scrolls so that a sentence is in view together with its question.
    ///
    /// The upper fade does not reach the open word. If the choices go on below the area, its edge
    /// cuts a row in the middle, so it is seen that there is more.
    ///
    /// - Parameters:
    ///   - top: The upper edge of the sentence in the text.
    ///   - question: The height of its question.
    ///   - rows: The choices of the question.
    ///   - now: How far the text has scrolled now.
    /// - Returns: The way from the top of the text, in points.
    func offset(top: Double, question: Double, rows: QuestionRows, now: Double) -> Double {
        let highest = max(top - Design.headFade, 0)
        let foot = top + line + question
        let needed = max(foot - area, 0)
        if needed <= highest { return min(max(now, needed), highest) }
        let start = top + line + rows.start(in: question)
        let seen = highest + area - start
        let cut = max((seen - rows.height.half).truncatingRemainder(dividingBy: rows.height), 0)
        if cut <= highest { return highest - cut }
        // The way is too short for the middle of a row, so the end that comes closer has to do.
        return cut - highest < rows.height - cut ? 0 : highest
    }
}

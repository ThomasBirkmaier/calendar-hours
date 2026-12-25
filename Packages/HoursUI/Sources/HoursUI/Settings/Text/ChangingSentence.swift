import HoursScreen
import SwiftUI

/// The sentence about the commute, whose words change at once as days on site come into use or go.
///
/// The words fade where they stand, and the sentence is laid out only for its end. So the frame
/// belongs to none of them, and goes from the last word to the next one meanwhile.
struct ChangingSentence: View {
    private typealias Change = SettingsDesign.Change

    /// The sentence, which has a single framed word.
    let sentence: SettingsSentence
    /// Whether the question of another sentence is open, so that this one steps back.
    let isResting: Bool
    /// Does what a tap asks for.
    let take: (Step) -> Void
    /// Where the frame has to stand, or nil until the word has a place.
    @State
    private var place: WordPlace?
    /// Whether it stood around the other word before.
    @State
    private var comesFromOther = false
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        if let word = sentence.words.first {
            ZStack(alignment: .leading) {
                SentenceView(sentence: sentence, isResting: isResting, take: take) { new in
                    comesFromOther = place.map { $0.isQuiet != new.isQuiet } ?? false
                    place = new
                }
                .id(word.isQuiet)
                .fades(
                    in: reducesMotion ? .crossing : .even(Change.wordsCome),
                    out: reducesMotion ? .crossing : .even(Change.wordsGo),
                )
            }
            .background(alignment: .topLeading) { frame(.init(of: word, isResting: isResting)) }
            .coordinateSpace(.named(WordPlace.area))
        }
    }

    /// Returns the frame where the word stands.
    private func frame(_ look: FramedWordStyle.Look) -> some View {
        ZStack(alignment: .topLeading) {
            if let place {
                WordFrame(look: look, isPressed: false)
                    // Only its look takes the time of the look, not the way that it moves.
                    .geometryGroup()
                    .frame(width: place.box.width, height: place.box.height)
                    .offset(x: place.box.minX, y: place.box.minY)
                    .animation(reducesMotion ? nil : .gliding(Change.frame), value: place.isQuiet)
                    // For who wants less motion, a new frame takes the place of the last one.
                    .id(reducesMotion && place.isQuiet)
                    .fades(in: comesFromOther ? .crossing : nil, out: .crossing)
            }
        }
    }
}

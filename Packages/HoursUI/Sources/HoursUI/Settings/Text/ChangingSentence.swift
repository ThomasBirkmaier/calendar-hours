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
    /// Where the words stand that have been seen, by whether they are quiet.
    ///
    /// The last word still tells its place while it fades, so each has one of its own.
    @State
    private var places: [Bool: WordPlace] = [:]
    /// Whether the word that has come last is quiet, also when it comes back while it still fades.
    @State
    private var isQuiet = false
    /// Whether it stood around the other word before.
    @State
    private var comesFromOther = false
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    var body: some View {
        if let word = sentence.words.first {
            ZStack(alignment: .leading) {
                SentenceView(sentence: sentence, isResting: isResting, take: take) { place in
                    places[place.isQuiet] = place
                }
                .id(word.isQuiet)
                .fades(
                    in: reducesMotion ? .crossing : .even(Change.wordsCome),
                    out: reducesMotion ? .crossing : .even(Change.wordsGo),
                )
            }
            .onChange(of: word.isQuiet, initial: true) { _, new in
                isQuiet = new
                comesFromOther = places[!new] != nil
            }
            .background(alignment: .topLeading) { frame(.init(of: word, isResting: isResting)) }
            .coordinateSpace(.named(WordPlace.area))
        }
    }

    /// Returns the frame where the word stands.
    private func frame(_ look: FramedWordStyle.Look) -> some View {
        ZStack(alignment: .topLeading) {
            if let place = places[isQuiet] ?? places[!isQuiet] {
                WordFrame(look: look, isPressed: false)
                    // Only its look takes the time of the look, not the way that it moves.
                    .geometryGroup()
                    .frame(width: place.box.width, height: place.box.height)
                    .offset(place.offset)
                    .animation(reducesMotion ? nil : .gliding(Change.frame), value: place.isQuiet)
                    // For who wants less motion, a new frame takes the place of the last one.
                    .id(reducesMotion && place.isQuiet)
                    .fades(in: comesFromOther ? .crossing : nil, out: .crossing)
            }
        }
    }
}

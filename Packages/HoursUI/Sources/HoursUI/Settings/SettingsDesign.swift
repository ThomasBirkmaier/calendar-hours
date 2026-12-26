/// The numbers of the settings that only their views need: lengths in points, times in seconds.
enum SettingsDesign {
    /// The text as a whole.
    enum Text {
        /// What an introduction above the sentences takes.
        static let introduction = 34.0
        /// What an introduction can lose of its size so that it fits.
        static let least = 0.65
        /// How high the text fades out at its edges where it goes on.
        static let headFade = 18.0
        static let footFade = 22.0
    }

    /// How the text comes and goes with the figures.
    enum Curtain {
        /// The part of the way to the settings in which the text comes.
        static let comes = 0.05...0.5
        /// How long it takes to go.
        static let goes = 0.12
        /// How far above the line of the week the text is cut off.
        static let edge = 18.0
    }

    /// How the sentences come at the first start, one after the other.
    enum FirstStart {
        static let delay = 0.25
        static let step = 0.09
        static let comes = 0.5
        static let lower = 10.0
    }

    /// A sentence with its words.
    enum Sentence {
        static let size = 22.0
        /// The letters stand closer than the font has them, as a part of the size.
        static let tracking = -0.012
        /// Between the words around a framed word and its frame.
        static let space = 5.5
        /// How much higher and wider than its frame the box of a word is.
        static let higher = 7.0
        static let wider = 3.0
        /// How long a word takes to be filled.
        static let fill = 0.2
        /// How much smaller a sentence can get so that it fits into its line, as parts of its size.
        static let less = 0.9
        static let small = 0.8
        static let least = 0.7
    }

    /// How a sentence changes as days on site come into use or are not used any more, from when to
    /// when.
    enum Change {
        /// The last words go, and the next ones come where they will stand.
        static let wordsGo = 0...0.11
        static let wordsCome = 0.24...0.44
        /// The frame goes from the last word to the next one.
        static let frame = 0.1...0.48
        /// The place of the sentence of the goal closes and opens, while the sentence goes or
        /// comes back.
        static let goal = 0...0.48
        static let goalGoes = 0...0.15
        static let goalComes = 0.15...0.4
    }

    /// The last line, which leads to the privacy policy and to the deletion of all settings.
    enum Links {
        static let size = 15.0
        static let height = 40.0
        /// Between the words.
        static let gap = 24.0
        /// How far the box of each goes over its sides.
        static let over = 8.0
    }

    /// The question below a sentence.
    enum Question {
        static let head = 4.0
        static let foot = 14.0
        /// How long the question takes to unfold, to be seen and to be in view.
        static let unfolds = 0.38
        static let comes = 0.25
        static let scrolls = 0.42
        /// The height of a choice, and that of a holiday or a target.
        static let choice = 44.0
        static let row = 48.0
        /// From one line of a text among the choices to the next one, and what stays free above
        /// and below an explanation.
        static let line = 19.0
        static let above = 8.0
        static let below = 10.0
        /// How far the fill of a touched row goes over its sides, and how far anything does.
        static let over = 8.0
        static let reach = 16.0

        /// Returns the height of a row, which is never too low for a finger.
        static func box(_ height: Double, _ scale: Double) -> Double {
            max(height * scale, choice)
        }
    }
}

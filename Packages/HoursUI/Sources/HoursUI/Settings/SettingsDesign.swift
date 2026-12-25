/// The numbers of the settings that only their views need: lengths in points, times in seconds.
enum SettingsDesign {
    /// The text as a whole.
    enum Text {
        /// What stays free above the first sentence, and below the text down to the lines.
        static let head = 6.0
        static let foot = 8.0
        /// The height of a sentence, the number of them, and what stays free below the last one.
        static let sentence = 37.0...52.0
        static let sentences = 7.0
        static let rest = 80.0
        static let introduction = 34.0
        /// What an introduction can lose of its size so that it fits.
        static let least = 0.8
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
        /// What stays free around a text above or below the choices.
        static let air = 8.0
        /// How far the fill of a touched row goes over its sides, and how far anything does.
        static let over = 8.0
        static let reach = 16.0
    }
}

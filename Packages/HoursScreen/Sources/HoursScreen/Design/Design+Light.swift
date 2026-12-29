import Foundation

extension Design {
    /// How far the picture steps back while a sentence of the settings is read beside it.
    enum Light {
        /// How much is left of what the sentence is not about, below a pointer and while its
        /// question is open.
        static let pointed = 0.42
        static let asked = 0.27
        /// The part of it that somebody who wants more contrast sees go.
        static let lessForContrast = 0.4
        /// How long the light takes to come and to go.
        static let fades = 0.45
        /// How long everything is lit after an answer, so that its effect is seen: a little longer
        /// than the strip takes to the week that changes and back.
        static let afterAnswer = 1.6

        /// The dot of a day off in a year, as a part of the width of a week, and how small and how
        /// large it can be.
        static let dot = 0.13
        static let dots = 2.0...3.5
    }
}

/// The light around the runner, which only a view needs, in points.
///
/// Each shadow is the form of the glass, smaller on each side, further down and with a Gaussian
/// blur.
enum RunnerDesign {
    /// The shadow that is always there and lies close to the form.
    enum Close {
        static let lower = 1.0
        static let blur = 1.0
    }

    /// The wide shadow that is always there.
    enum Wide {
        static let smaller = 11.0
        static let lower = 9.0
        static let blur = 10.0
    }

    /// The shadow that comes when the glass grows under a finger.
    enum Lifted {
        static let smaller = 10.0
        static let lower = 16.0
        static let blur = 15.0
        /// The blur of the shade inside of the form, which comes with it.
        static let innerBlur = 7.0
        /// How far around the form the blur of this shade still finds something, which is more
        /// than three times the blur.
        static let reachOfShade = 28.0
        /// How far the glass has grown at its top when both are there in full.
        static let growth = 7.0
    }
}

import HoursCore
import HoursScreen

extension Period.Unit {
    /// The part of the picture to which the attendance rate of a period of this length belongs.
    var litRate: Light.Part { self == .month ? .rateOfMonth : .rates }
}

extension Light {
    /// Returns how much is seen of a text that says something of a part of the picture.
    ///
    /// Now is never pale.
    func strength(of part: Part, _ tone: Tone) -> Double { tone == .now ? 1 : self[part] }
}

public import Foundation

/// One thing that is drawn.
///
/// The marks of a picture serve everything that has to agree with it: the drawing in the app and in
/// the widgets, the touches and the tests.
public struct Mark: Hashable, Sendable {
    /// The forms that things have.
    public enum Form: Hashable, Sendable {
        /// A day or an event, filled when it is on site and only outlined when it is not.
        case block(CGRect, radius: Double, isFilled: Bool)
        /// A line between two points.
        case line(CGPoint, CGPoint, width: Double)
        /// A dot, such as a day off.
        case dot(CGPoint, radius: Double)
        /// A text that moves with the picture.
        case label(Label)
    }

    /// The form.
    public let form: Form
    /// What the colour stands for.
    public let tone: Tone
    /// How much of it is seen, from 0 to 1.
    public private(set) var opacity: Double

    /// Returns the mark with only a part of it seen.
    func faded(to part: Double) -> Self {
        var mark = self
        mark.opacity *= part
        return mark
    }
}

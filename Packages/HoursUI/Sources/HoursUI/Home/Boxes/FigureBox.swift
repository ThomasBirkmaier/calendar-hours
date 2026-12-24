import CoreGraphics
import HoursScreen

/// The box in which a finger opens or closes a figure.
struct FigureBox: Identifiable {
    /// What a tap does.
    let id: Step
    /// Where it lies.
    let box: CGRect
}

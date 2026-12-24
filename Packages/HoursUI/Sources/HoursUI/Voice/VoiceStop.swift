import CoreGraphics
import HoursScreen

/// Something at which VoiceOver stops, and the place where it draws its frame.
struct VoiceStop: Identifiable {
    /// The place in the order.
    let id: Int
    /// What is spoken.
    let element: SpokenHome.Element
    /// Where it lies on the screen.
    let box: CGRect

    /// The name by which a test finds the hours or the days on site of a period, or nil for
    /// everything else.
    var name: String? {
        guard case .step(.tap(let open)) = element.tap else { return nil }
        return switch open {
        case .hours(let unit): "hours of the \(unit)"
        case .attendance(let unit): "days on site of the \(unit)"
        default: nil
        }
    }
}

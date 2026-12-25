import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// Something at which VoiceOver stops, and the place where it draws its frame.
    struct VoiceStop: Identifiable, Equatable {
        /// What tells it from all others.
        let id: VoiceName
        /// Its place in the order.
        let order: Int
        /// What is spoken.
        let element: SpokenHome.Element
        /// Where it lies on the screen.
        let box: CGRect

        /// The name by which a test finds the hours or the days on site of a period, or nil for
        /// everything else.
        var identifier: String? {
            guard case .step(.tap(let open)) = element.tap else { return nil }
            return switch open {
            case .hours(let unit): "hours of the \(unit)"
            case .attendance(let unit): "days on site of the \(unit)"
            default: nil
            }
        }
    }
}

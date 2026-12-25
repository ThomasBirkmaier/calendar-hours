import HoursScreen
import SwiftUI

extension SpokenHome.Element.Disclosure {
    /// What VoiceOver says about it.
    var spoken: Text {
        switch self {
        case .open: Text("Open")
        case .closed: Text("Closed")
        }
    }

    /// Returns the state of something that a tap opens and closes.
    static func of(isOpen: Bool) -> Self { isOpen ? .open : .closed }
}

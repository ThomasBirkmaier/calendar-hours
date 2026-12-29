import Foundation
import SwiftUI

/// Takes the focus from a view when an option of the app asks for it.
struct LeftOut: ViewModifier {
    /// The option.
    let key: String

    func body(content: Content) -> some View {
        if UserDefaults.standard.bool(forKey: key) {
            content.focusable(false)
        } else {
            content
        }
    }
}

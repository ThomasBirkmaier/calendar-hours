#if os(macOS)
    import Foundation
    import SwiftUI

    /// Changes how a view takes part in the focus when an option of the app asks for it.
    struct LeftOut: ViewModifier {
        /// The option.
        let key: String

        private var isOn: Bool { UserDefaults.standard.bool(forKey: key) }

        func body(content: Content) -> some View {
            if isOn, key == "scroll" {
                content.focusable(false)
            } else if isOn, key == "section" || key == "inside" {
                content.focusSection()
            } else if isOn, key == "keys" {
                content.modifier(TabOrder())
            } else {
                content
            }
        }
    }
#endif

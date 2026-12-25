import SwiftUI

/// Fills the box of a button while a finger lies on it.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxHeight: .infinity)
            .modifier(PressFill(isPressed: configuration.isPressed))
    }
}

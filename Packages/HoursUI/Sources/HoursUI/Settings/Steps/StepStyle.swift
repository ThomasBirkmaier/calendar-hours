import SwiftUI

/// Gives the icon of a small button its box and fills it while a finger lies on it.
struct StepStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: StepDesign.box, height: StepDesign.box)
            .modifier(PressFill(isPressed: configuration.isPressed))
    }
}

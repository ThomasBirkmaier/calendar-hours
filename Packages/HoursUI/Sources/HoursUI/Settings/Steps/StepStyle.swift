import SwiftUI

/// Gives the icon of a small button its box and fills it while a finger lies on it.
struct StepStyle: ButtonStyle {
    @Environment(\.settingsSizes)
    private var sizes

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: sizes.button, height: sizes.button)
            .modifier(PressFill(isPressed: configuration.isPressed))
    }
}

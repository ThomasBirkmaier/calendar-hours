import SwiftUI

/// Looks like `StepStyle` and lets a figure run on while a finger holds the button.
struct HeldStyle: ButtonStyle {
    /// Counts the steps of the finger.
    let run: HeldRun
    /// Is called when the finger has left, wherever it is then.
    let leave: () -> Void
    @Environment(\.settingsSizes)
    private var sizes

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        configuration.label
            .frame(width: sizes.button, height: sizes.button)
            .modifier(PressFill(isPressed: isPressed))
            .onChange(of: isPressed) { if !$1 { leave() } }
            .task(id: isPressed) {
                // The tap that a finger ends with comes before this, so it still knows of the run.
                if isPressed { await run.run() } else { run.rest() }
            }
    }
}

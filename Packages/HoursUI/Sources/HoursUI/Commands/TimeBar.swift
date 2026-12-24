import SwiftUI

/// The buttons at the bottom of the screen that go through time.
struct TimeBar: View {
    /// The session that takes the steps.
    let session: Session

    var body: some View {
        GlassEffectContainer {
            HStack {
                ForEach(TimeStep.allCases, id: \.self) { step in
                    Button {
                        session.take(step.step)
                    } label: {
                        if let symbol = step.symbol {
                            Image(systemName: symbol)
                        } else {
                            Text(step.title)
                        }
                    }
                    .accessibilityLabel(step.title)
                }
            }
            .buttonStyle(.glass)
            .controlSize(.large)
        }
    }
}

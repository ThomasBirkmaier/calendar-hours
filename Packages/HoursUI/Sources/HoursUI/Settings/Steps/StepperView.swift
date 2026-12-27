import HoursScreen
import SwiftUI

/// A figure between the buttons for less and for more.
///
/// While a button is held, the figure shows how far it has run. The setting changes once, when the
/// finger has left.
struct StepperView: View {
    /// The figure as it is set.
    let figure: SteppedFigure
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @State
    private var less = HeldRun(clock: ContinuousClock())
    @State
    private var more = HeldRun(clock: ContinuousClock())
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    /// The figure to which a held button has run.
    private var shown: SteppedFigure {
        let count = more.steps - less.steps
        return count == 0 ? figure : figure.stepped(by: count, formats)
    }

    var body: some View {
        let now = shown
        HStack(spacing: 0) {
            button(figure.less, now.spoken, less, isAtEnd: now.less.tap == nil, .less)
            Text(verbatim: now.text)
                .lettering(sizes.name, .semibold, .ink)
                .frame(minWidth: StepDesign.figure * scale * sizes.letters)
                // The buttons speak the figure as their value.
                .accessibilityHidden(true)
            button(figure.more, now.spoken, more, isAtEnd: now.more.tap == nil, .more)
        }
        .fixedSize()
        // The steps belong to the figure for which the finger came.
        .onChange(of: figure) { endRuns() }
        .onDisappear(perform: leave)
    }

    private func button(
        _ text: TapText,
        _ value: String,
        _ run: HeldRun,
        isAtEnd: Bool,
        _ sign: StepSign,
    ) -> some View {
        StepButton(text: text, value: value, isAtEnd: isAtEnd) { tap in
            // The end of a run is no tap.
            if !run.hasRun { take(tap) }
        } sign: {
            StepIcon(sign: sign)
        }
        .buttonStyle(HeldStyle(run: run, leave: leave))
    }

    private func endRuns() {
        less.end()
        more.end()
    }

    private func leave() {
        let reached = shown
        endRuns()
        if reached != figure { take(.change(reached.change)) }
    }
}

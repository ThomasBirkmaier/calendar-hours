import HoursScreen
import SwiftUI

/// A weekly target with the month from which it applies, and the button that takes it away.
///
/// The earliest one has words in place of the month, and no button that moves it.
struct TargetRowView: View {
    /// The target.
    let row: TargetRow
    /// Whether the hours stand beside the month and not below it.
    let hasOneLine: Bool
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    var body: some View {
        Group {
            if hasOneLine {
                HStack(spacing: 0) {
                    month
                    Spacer(minLength: 0)
                    hours
                    removal
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        month
                        Spacer(minLength: 0)
                        removal
                    }
                    hours.padding(.leading, -sizes.left)
                }
            }
        }
        .buttonStyle(StepStyle())
        .frame(minHeight: sizes.box(sizes.target, scale))
        .accessibilityElement(children: .contain)
    }

    private var hours: some View { StepperView(figure: row.hours, formats: formats, take: take) }

    @ViewBuilder
    private var month: some View {
        if let move = row.move {
            HStack(spacing: 0) {
                step(move.earlier, .earlier)
                start.frame(minWidth: StepDesign.month * scale * sizes.letters)
                step(move.later, .later)
            }
            .padding(.leading, -sizes.left)
        } else {
            start
        }
    }

    private var start: some View {
        Text(verbatim: row.start)
            .lettering(sizes.name, .regular, .ink)
            // The buttons speak it with their values.
            .accessibilityHidden(true)
    }

    private var removal: some View {
        Group {
            if let text = row.removal {
                StepButton(text: text, value: "", isAtEnd: false, take: take) {
                    StepIcon(sign: .cross)
                }
            } else {
                // The hours stand below those of the rows that have a cross.
                Color.clear.frame(width: sizes.button, height: sizes.button)
            }
        }
        .padding(.trailing, -sizes.right)
    }

    private func step(_ text: TapText, _ sign: StepSign) -> some View {
        StepButton(text: text, value: row.start, isAtEnd: text.tap == nil, take: take) {
            StepIcon(sign: sign)
        }
    }
}

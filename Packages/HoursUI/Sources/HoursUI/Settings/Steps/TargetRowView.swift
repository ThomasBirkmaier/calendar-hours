import HoursScreen
import SwiftUI

/// A weekly target with the month from which it applies, and the button that takes it away.
///
/// The earliest one has words in place of the month, and no button but those for its hours.
struct TargetRowView: View {
    /// The target.
    let row: TargetRow
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.textScale)
    private var scale

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                month
                Spacer(minLength: 0)
                hours
                removal
            }
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    month
                    Spacer(minLength: 0)
                    removal
                }
                hours.padding(.leading, -StepDesign.left)
            }
        }
        .buttonStyle(StepStyle())
        .frame(minHeight: SettingsDesign.Question.box(SettingsDesign.Question.row, scale))
        .accessibilityElement(children: .contain)
    }

    private var hours: some View { StepperView(figure: row.hours, formats: formats, take: take) }

    @ViewBuilder
    private var month: some View {
        if let buttons = row.buttons {
            HStack(spacing: 0) {
                step(buttons.earlier, .earlier)
                start.frame(minWidth: StepDesign.month * scale)
                step(buttons.later, .later)
            }
            .padding(.leading, -StepDesign.left)
        } else {
            start
        }
    }

    private var start: some View {
        Text(verbatim: row.start)
            .lettering(HomeDesign.Size.name, .regular, .ink)
            // The buttons speak it with their values.
            .accessibilityHidden(true)
    }

    private var removal: some View {
        Group {
            if let buttons = row.buttons {
                StepButton(text: buttons.removal, value: "", isAtEnd: false, take: take) {
                    StepIcon(sign: .cross)
                }
            } else {
                // The hours stand below each other in all rows.
                Color.clear.frame(width: StepDesign.box, height: StepDesign.box)
            }
        }
        .padding(.trailing, -StepDesign.right)
    }

    private func step(_ text: TapText, _ sign: StepSign) -> some View {
        StepButton(text: text, value: row.start, isAtEnd: text.tap == nil, take: take) {
            StepIcon(sign: sign)
        }
    }
}

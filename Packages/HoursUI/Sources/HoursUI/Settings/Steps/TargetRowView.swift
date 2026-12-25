import HoursScreen
import SwiftUI

/// A weekly target with the month from which it applies, and the button that takes it away.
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

    private var month: some View {
        HStack(spacing: 0) {
            step(row.earlier, .earlier)
            Text(verbatim: row.month)
                .lettering(HomeDesign.Size.name, .regular, .ink)
                .frame(minWidth: StepDesign.month * scale)
                // The chevrons speak the month as their value.
                .accessibilityHidden(true)
            step(row.later, .later)
        }
        .padding(.leading, -StepDesign.left)
    }

    private var removal: some View {
        StepButton(text: row.removal, value: "", isAtEnd: false, take: take) {
            StepIcon(sign: .cross)
        }
        .padding(.trailing, -StepDesign.right)
    }

    private func step(_ text: TapText, _ sign: StepSign) -> some View {
        StepButton(text: text, value: row.month, isAtEnd: text.tap == nil, take: take) {
            StepIcon(sign: sign)
        }
    }
}

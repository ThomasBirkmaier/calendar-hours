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
    @Environment(\.isList)
    private var isList

    var body: some View {
        Group {
            if isList {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        month
                        Spacer(minLength: 0)
                        removal
                    }
                    hours.padding(.leading, -StepDesign.left)
                }
            } else {
                HStack(spacing: 0) {
                    month
                    Spacer(minLength: 0)
                    hours
                    removal
                }
            }
        }
        .buttonStyle(StepStyle())
        .frame(minHeight: SettingsDesign.Question.row * scale)
        .accessibilityElement(children: .contain)
    }

    private var hours: some View { StepperView(figure: row.hours, formats: formats, take: take) }

    private var month: some View {
        HStack(spacing: 0) {
            step(row.earlier, .earlier)
            Text(verbatim: row.month)
                .lettering(HomeDesign.Size.name, .regular, .ink)
                .frame(minWidth: StepDesign.month * scale)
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

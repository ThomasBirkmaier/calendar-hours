import HoursScreen
import SwiftUI

/// The goal for the days on site and the switch for it.
struct GoalView: View {
    /// The goal.
    let page: GoalPage
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.palette)
    private var palette
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale

    private var isOn: Binding<Bool> {
        Binding {
            page.goal != nil
        } set: { new in
            if new != (page.goal != nil), let tap = page.toggle.tap { take(tap) }
        }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: ChoiceDesign.gap) {
                title
                Spacer(minLength: 0)
                stepper
                toggle
            }
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: ChoiceDesign.gap) {
                    title
                    Spacer(minLength: 0)
                    toggle
                }
                stepper.padding(.leading, -sizes.left)
            }
        }
        .frame(minHeight: sizes.box(sizes.target, scale))
        .accessibilityElement(children: .contain)
    }

    private var title: some View {
        Text(verbatim: page.title)
            .lettering(sizes.name, .regular, .ink)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var stepper: some View {
        if let goal = page.goal {
            StepperView(figure: goal, formats: formats, take: take)
        }
    }

    private var toggle: some View {
        Toggle(isOn: isOn) { Text(verbatim: page.toggle.spoken) }
            .toggleStyle(.switch)
            .labelsHidden()
            .tint(palette.switchOn)
            .fixedSize()
            .answersKeys(page.toggle.tap, isSeen: true) { isOn.wrappedValue.toggle() }
    }
}

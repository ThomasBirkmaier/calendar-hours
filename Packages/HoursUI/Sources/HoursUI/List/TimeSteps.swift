import HoursScreen
import SwiftUI

/// Two buttons that lead back and on, with the name of the period between them.
struct TimeSteps: View {
    private static let chevron = 16.0

    /// The name of the period.
    let name: String
    /// What the strip would go on by.
    let strip: StripValue
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.signScale)
    private var signs

    var body: some View {
        HStack(spacing: ListDesign.column) {
            button(.back)
            Text(verbatim: name)
                .listText(.body, .semibold, .ink)
                .frame(maxWidth: .infinity)
            button(.forward)
        }
        .padding(.vertical, ListDesign.air)
    }

    private func button(_ step: TimeStep) -> some View {
        Button {
            take(.step(step.step))
        } label: {
            SideChevron(
                isForward: step == .forward,
                height: Self.chevron * signs,
                line: GlassDesign.line * signs,
            )
            .frame(width: ListDesign.box, height: ListDesign.box)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text(verbatim: step.name(on: strip)))
    }
}

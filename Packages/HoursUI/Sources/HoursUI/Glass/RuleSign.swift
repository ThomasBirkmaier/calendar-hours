import HoursScreen
import SwiftUI

/// The sign in front of a rule, as the line of the week and the strip draw it.
struct RuleSign: View {
    private typealias Design = SignDesign

    /// What it stands for.
    let sign: RuleLine.Sign
    @Environment(\.palette)
    private var palette
    @Environment(\.displayScale)
    private var density
    @Environment(\.signScale)
    private var scale

    var body: some View {
        content.frame(width: Design.width * scale, height: Design.height * scale)
    }

    @ViewBuilder
    private var content: some View {
        switch sign {
        case .work:
            HStack(spacing: Design.Work.gap * scale) {
                block(Design.Work.first, Design.Work.height, corner: Design.Work.corner)
                block(Design.Work.second, Design.Work.height, corner: Design.Work.corner)
            }
        case .onSite: block(Design.Site.width, Design.Site.height, corner: Design.Site.corner)
        case .atHome:
            RoundedRectangle(cornerRadius: Design.Home.corner * scale, style: .circular)
                .strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
                .frame(width: Design.Home.width * scale, height: Design.Home.height * scale)
        case .dayOff:
            Circle().fill(palette.color(of: .soft)).frame(width: Design.dot * scale)
        case .target: weeks
        case .today: today
        }
    }

    private var weeks: some View {
        HStack(alignment: .bottom, spacing: Design.Target.gap * scale) {
            VStack(spacing: Design.Target.air * scale) {
                Rectangle()
                    .fill(palette.color(of: .soft))
                    .frame(
                        width: Design.Target.width * scale,
                        height: PixelGrid(density: density).width(LineWidth.target),
                    )
                block(Design.Target.width, Design.Target.below, corner: Design.Target.corner)
            }
            block(Design.Target.width, Design.Target.reached, corner: Design.Target.corner)
        }
    }

    private var today: some View {
        HStack(spacing: HoursBar.gap * scale) {
            hours(left: HoursBar.thickness * Bar.corner, right: 0)
            Rectangle()
                .fill(palette.color(of: .now))
                .frame(
                    width: PixelGrid(density: density).width(LineWidth.now),
                    height: HoursBar.mark * scale,
                )
            hours(left: 0, right: HoursBar.thickness * Bar.corner)
        }
        .frame(width: Design.bar * scale)
    }

    /// Returns the bar on one side of today with its corners, which takes the width that is left.
    private func hours(left: Double, right: Double) -> some View {
        UnevenRoundedRectangle(
            topLeadingRadius: left * scale,
            bottomLeadingRadius: left * scale,
            bottomTrailingRadius: right * scale,
            topTrailingRadius: right * scale,
            style: .circular,
        )
        .fill(palette.color(of: .ink))
        .frame(height: HoursBar.thickness * scale)
    }

    private func block(_ width: Double, _ height: Double, corner: Double) -> some View {
        RoundedRectangle(cornerRadius: corner * scale, style: .circular)
            .fill(palette.color(of: .site))
            .frame(width: width * scale, height: height * scale)
    }
}

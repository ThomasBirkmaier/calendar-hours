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

    var body: some View {
        content.frame(width: Design.width, height: Design.height)
    }

    @ViewBuilder
    private var content: some View {
        switch sign {
        case .work:
            HStack(spacing: Design.Work.gap) {
                block(Design.Work.first, Design.Work.height, corner: Design.Work.corner)
                block(Design.Work.second, Design.Work.height, corner: Design.Work.corner)
            }
        case .onSite: block(Design.Site.width, Design.Site.height, corner: Design.Site.corner)
        case .atHome:
            RoundedRectangle(cornerRadius: Design.Home.corner, style: .circular)
                .strokeBorder(palette.color(of: .home), lineWidth: LineWidth.plain)
                .frame(width: Design.Home.width, height: Design.Home.height)
        case .dayOff:
            Circle().fill(palette.color(of: .soft)).frame(width: Design.dot)
        case .today: mark
        }
    }

    private var mark: some View {
        let grid = PixelGrid(density: density)
        return ZStack {
            Rectangle()
                .fill(palette.color(of: .ink))
                .frame(width: Design.line, height: grid.width(LineWidth.target))
            Rectangle()
                .fill(palette.color(of: .now))
                .frame(width: grid.width(LineWidth.now), height: Design.mark)
        }
    }

    private func block(_ width: Double, _ height: Double, corner: Double) -> some View {
        RoundedRectangle(cornerRadius: corner, style: .circular)
            .fill(palette.color(of: .site))
            .frame(width: width, height: height)
    }
}

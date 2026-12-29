import HoursScreen
import SwiftUI

/// The hours of the week with their target and the sign that figures open.
struct WeekHours: View {
    /// From the end of the target to the middle of the chevron, and how far it stands above the
    /// foot, as a part of the size of the target.
    private static let chevron = 14.0
    private static let rise = 0.3
    /// Half of the width of the chevron.
    private static let half = 5.0
    /// From the end of the target to what else is said of the week, across the chevron, which is
    /// not seen there.
    private static let remark = 20.0
    /// The part of the way into the week on which it goes, also below a finger.
    private static let signGoes = 0.0...0.3

    /// What the week says.
    let week: WeekPage
    /// Whether nothing is open above the strip.
    let isAtRest: Bool
    /// Where everything stands.
    let measures: HomeMeasures
    @Environment(\.palette)
    private var palette
    @Environment(\.light)
    private var light

    private var heights: Heights { measures.heights }
    private var isDash: Bool { week.hours.actual.content == nil }
    private var size: Double {
        heights.figureSize * (isDash ? HomeDesign.Week.dash.mixed(with: 1, measures.lining) : 1)
    }
    /// How far the hours have turned into days on site.
    private var share: Double { measures.share.part(of: 0...1) }
    private var leastTarget: Double { min(HomeDesign.Week.leastTarget, heights.targetSize) }
    private var gap: Double {
        HomeDesign.Week.target
            .mixed(with: HomeDesign.Week.targetInOpen, measures.opening.part(of: 0...1))
            .mixed(with: HomeDesign.Week.targetInLine, max(share, measures.lining))
    }

    /// Whether the sign that figures open stands behind the target.
    ///
    /// In a window it stays there while the week is open, and turns round, because it is the way
    /// back.
    private var hasSign: Bool {
        guard measures.hasTitleBar else { return isAtRest }
        return week.hours.isButton && (isAtRest || week.hours.isOpen)
    }
    private var turnOfSign: Double {
        measures.hasTitleBar ? measures.opening.part(of: 0...1) : 0
    }
    private var strengthOfSign: Double {
        measures.hasTitleBar ? 1 : measures.opening.rest(of: Self.signGoes)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if let hours = week.hours.text {
                FigureText(text: hours, number: week.hours.actualNumber)
                    .tracking(size * HomeDesign.Week.tracking * (1 - measures.lining))
                    .font(.system(size: size, weight: .medium))
                    .foregroundStyle(palette.color(of: week.hours.tone))
                    .opacity(light[.hours])
                    .layoutPriority(1)
                target
                Chevron(turn: turnOfSign, rise: heights.targetSize * Self.rise)
                    .padding(.leading, Self.chevron - Self.half)
                    // Beside the open days on site, the target needs the room of the chevron.
                    .padding(.leading, -share * (Self.chevron + Self.half))
                    .opacity(hasSign ? 1 : 0)
                    .animation(.calm(Springs.sign), value: hasSign)
                    .opacity(measures.strengthOfNotes * strengthOfSign)
                WeekRemark(week: week, strength: measures.behindTarget * light[.target])
                    .padding(.leading, Self.remark - Self.chevron - Self.half)
            }
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(leastTarget / heights.targetSize)
        .modifier(Following(text: week.hours.text ?? "", seconds: Springs.target))
        .stands(place)
    }

    @ViewBuilder
    private var target: some View {
        if let words = week.hours.behindActual {
            FigureText(text: words, number: week.hours.targetNumber)
                .font(.system(size: heights.targetSize))
                .tracking(Lettering.mark(of: measures.text))
                .foregroundStyle(palette.color(of: .soft))
                .opacity(light[.target])
                .frame(minWidth: room(for: words))
                .padding(.leading, gap)
        }
    }

    /// The target ends as far before the end of the hours as the chevron stands behind it.
    ///
    /// In the settings it ends where the column does, and the chevron would stand behind that.
    private var place: TextPlace {
        let over = size * HomeDesign.Week.hoursOver * (1 - measures.lining)
        let sign = (Self.half * (1 - share)).mixed(with: Self.chevron + Self.half, measures.lining)
        return TextPlace(
            foot: heights.figure,
            left: measures.columns.left - over,
            right: measures.endOfHours(
                measures.columns.hours + sign,
                before: week.difference.content?.text,
            ),
            lean: .part(measures.lining),
        )
    }

    /// Returns the least room of the target, with a little to spare.
    ///
    /// In a space that is exactly as wide as the text, the system cuts it.
    private func room(for target: String) -> Double {
        SystemFont.width(of: target, size: leastTarget, weight: .regular).rounded(.up)
    }
}

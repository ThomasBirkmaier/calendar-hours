import HoursScreen
import SwiftUI

/// The large figure of a widget with what stands behind it.
struct WidgetFigure: View {
    /// The sizes of a figure, in points.
    struct Look {
        /// The figure of a small widget.
        static let small = Self(
            size: WidgetDesign.Size.figure,
            tracking: WidgetDesign.Size.tracking,
            unit: WidgetDesign.Size.unit,
            gap: WidgetDesign.Small.gap,
        )
        /// The hours on the glass of the large widget.
        static let hours = Self(
            size: LargeDesign.Figure.hours,
            tracking: LargeDesign.Figure.hoursTracking,
            unit: LargeDesign.Figure.unit,
            gap: LargeDesign.Figure.gap,
        )
        /// The hours above the columns of the widget of seven weeks.
        static let weeks = Self(
            size: WeeksDesign.Figure.size,
            tracking: WeeksDesign.Figure.tracking,
            unit: WeeksDesign.Figure.unit,
            gap: WeeksDesign.Figure.gap,
        )
        /// The attendance rate beside those on the glass.
        static let rate = Self(
            size: LargeDesign.Figure.rate,
            tracking: LargeDesign.Figure.rateTracking,
            unit: 0,
            gap: 0,
        )

        /// How large the figure is, and how much closer than usual its digits stand.
        let size: Double
        let tracking: Double
        /// How large what stands behind it is, and the space between both.
        let unit: Double
        let gap: Double
    }

    /// The figure, or a word in its place.
    let text: String
    /// The same as a number, by whose value the digits roll, or nil.
    let number: Double?
    /// What stands behind it, such as “/ 36”, or nil.
    let unit: String?
    /// Whether it says nothing yet, such as “0”, so that it steps back.
    let isFaint: Bool
    /// The sizes.
    let look: Look

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(verbatim: text)
                .tracking(look.tracking)
                .lettering(look.size, .medium, isFaint ? .soft : .ink)
                .contentTransition(number.map { .numericText(value: $0) } ?? .opacity)
            if let unit {
                Text(verbatim: unit)
                    .lettering(look.unit, .regular, .soft)
                    .padding(.leading, look.gap - look.tracking)
                    // In a week of a hundred hours the large figure gets smaller.
                    .layoutPriority(1)
            }
        }
        .minimumScaleFactor(WidgetDesign.Small.least)
    }
}

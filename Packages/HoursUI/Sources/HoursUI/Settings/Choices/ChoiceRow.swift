import HoursScreen
import SwiftUI

/// A row that can be chosen: a name, what speaks for it, and a tick.
struct ChoiceRow<Lead: View>: View {
    /// The name.
    let name: String
    /// What stands behind the name because another one is called the same, or nil.
    let account: String?
    /// How high the bar of each day of a week is, as a part of the height of all, or nothing.
    let week: [Double]
    /// What speaks for the choice, and the longest one of all rows, which gives them their room.
    let evidence: String
    let widest: String
    /// Whether the row is chosen.
    let isChosen: Bool
    /// What stands in front of the name.
    @ViewBuilder
    let lead: Lead
    @Environment(\.palette)
    private var palette
    @Environment(\.textScale)
    private var scale

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                title
                Spacer(minLength: ChoiceDesign.gap)
                details
            }
            HStack(spacing: ChoiceDesign.gap) {
                // A long name ends with an ellipsis as long as enough of it can be read.
                title.frame(
                    idealWidth: ChoiceDesign.name * scale,
                    maxWidth: .infinity,
                    alignment: .leading,
                )
                details
            }
            twoLines
        }
        .frame(
            maxWidth: .infinity,
            minHeight: SettingsDesign.Question.box(SettingsDesign.Question.choice, scale),
            alignment: .leading,
        )
    }

    /// The name above what speaks for it, for where they have no room beside each other.
    private var twoLines: some View {
        HStack(spacing: ChoiceDesign.gap) {
            VStack(alignment: .leading, spacing: 0) {
                title
                words(evidence)
            }
            Spacer(minLength: 0)
            bars
            tick
        }
    }

    private var title: some View {
        HStack(spacing: 0) {
            lead
            Text(verbatim: name).lettering(HomeDesign.Size.name, .regular, .ink)
            if let account {
                words(account).padding(.leading, ChoiceDesign.gap)
            }
        }
    }

    private var details: some View {
        HStack(spacing: 0) {
            bars.padding(.trailing, week.isEmpty ? 0 : ChoiceDesign.Week.right)
            ZStack(alignment: .trailing) {
                words(widest).hidden()
                words(evidence)
            }
            .fixedSize()
            tick.padding(.leading, ChoiceDesign.Tick.left)
        }
    }

    @ViewBuilder
    private var bars: some View {
        if !week.isEmpty {
            WeekShape(days: week)
                .fill(isChosen ? palette.color(of: .site) : palette.color(of: .rail))
                .frame(width: WeekShape.width, height: ChoiceDesign.Week.height)
        }
    }

    private var tick: some View {
        Tick(isChosen: isChosen, size: ChoiceDesign.Tick.size, line: ChoiceDesign.Tick.line)
            .foregroundStyle(palette.color(of: .ink))
    }

    private func words(_ text: String) -> some View {
        Text(verbatim: text).lettering(HomeDesign.Size.small, .regular, .soft)
    }
}

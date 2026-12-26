import HoursScreen
import SwiftUI

/// A row that can be chosen: a name, what speaks for it, and a tick.
struct ChoiceRow<Lead: View>: View {
    /// The name.
    let name: String
    /// That the app suggests it, or the account of one of two calendars with the same name, or nil.
    let mark: String?
    /// How high the bar of each day of a week is, as a part of the height of all, or nothing.
    let week: [Double]
    /// What speaks for the choice, and the longest one of all rows with bars, so that these end at
    /// the same place.
    let evidence: String
    let widest: String
    /// Whether the row is chosen, or left out so that it stands back.
    let state: ChoiceState
    /// What stands in front of the name.
    @ViewBuilder
    let lead: Lead
    @Environment(\.palette)
    private var palette
    @Environment(\.settingsSizes)
    private var sizes
    @Environment(\.textScale)
    private var scale
    @Environment(\.signScale)
    private var signs

    private var isChosen: Bool { state == .chosen }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                title(with: nil)
                Spacer(minLength: ChoiceDesign.gap)
                details
            }
            HStack(spacing: ChoiceDesign.gap) {
                // A long name goes on below as long as there is enough room for its words.
                title(with: nil)
                    .frame(
                        idealWidth: ChoiceDesign.Name.least * scale,
                        maxWidth: .infinity,
                        alignment: .leading,
                    )
                details
            }
            stacked
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The name above what speaks for it, for where they have no room beside each other.
    ///
    /// Bars that have grown with large text would take the room of the name, so they stand below.
    private var stacked: some View {
        HStack(spacing: ChoiceDesign.gap) {
            HStack(spacing: 0) {
                lead
                VStack(alignment: .leading, spacing: ChoiceDesign.gap) {
                    name(with: evidence.isEmpty ? nil : evidence)
                    if signs > 1 { bars }
                }
            }
            Spacer(minLength: 0)
            if signs <= 1 { bars }
            tick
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
                .frame(width: WeekShape.width * signs, height: ChoiceDesign.Week.height * signs)
        }
    }

    private var tick: some View {
        typealias Design = ChoiceDesign.Tick
        return Tick(isChosen: isChosen, size: Design.size * signs, line: Design.line * signs)
            .foregroundStyle(palette.color(of: .ink))
    }

    private func title(with evidence: String?) -> some View {
        HStack(spacing: 0) {
            lead
            name(with: evidence)
        }
    }

    private func name(with evidence: String?) -> some View {
        ChoiceName(
            name: name,
            mark: mark,
            evidence: evidence,
            tone: state == .leftOut ? .soft : .ink,
        )
    }

    private func words(_ text: String) -> some View {
        Text(verbatim: text)
            .lettering(sizes.evidence, .regular, .soft)
            .modifier(OnMiddle(letters: sizes.letters))
    }
}

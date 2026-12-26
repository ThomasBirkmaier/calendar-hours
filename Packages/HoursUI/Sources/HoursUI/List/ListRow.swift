import HoursScreen
import SwiftUI

/// A name with its figure on the right, or below it when both do not fit.
struct ListRow: View {
    /// The name.
    let name: String
    /// The tone of the name, unless it stands out.
    let nameTone: Tone
    /// What stands between both, or nil when there is nothing.
    let detail: String?
    /// The figure, or nil as long as there is none.
    let value: String?
    /// The tone of the figure, which is soft for words and a dash in its place.
    let tone: Tone
    /// Whether the name stands out, because it is the one of today or of the week that is read.
    let isStrong: Bool

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: ListDesign.column) {
                title.lineLimit(1)
                Spacer(minLength: 0)
                middle.lineLimit(1)
                figure.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: ListDesign.gap) {
                title
                middle
                figure
            }
        }
    }

    private var title: some View {
        Text(verbatim: name)
            .listText(.subheadline, isStrong ? .semibold : .regular, isStrong ? .ink : nameTone)
    }

    @ViewBuilder
    private var middle: some View {
        if let detail { Text(verbatim: detail).listText(.subheadline, .regular, .soft) }
    }

    private var figure: some View {
        Text(verbatim: value ?? "")
            .listText(.subheadline, tone == .ink ? .semibold : .regular, tone)
    }
}

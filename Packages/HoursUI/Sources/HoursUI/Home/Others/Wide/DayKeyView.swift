import HoursScreen
import SwiftUI

/// What the signs of the days on the strip mean and how many there are of each, in one line or in
/// the places of a sheet, behind the name of the period.
struct DayKeyView: View {
    /// The signs.
    let key: DayKey
    /// Where everything stands.
    let measures: HomeMeasures

    /// The signs with their places on a sheet, of which the first one belongs to the period.
    private var cells: [(DayKey.Entry, Box)] {
        Array(zip(key.entries, measures.places.dropFirst()))
    }

    var body: some View {
        if measures.places.isEmpty {
            HStack(spacing: 0) {
                Text(verbatim: key.name.title)
                    .lettering(HomeDesign.Size.small, .regular, .soft)
                    .hidden()
                    .padding(.trailing, OthersRow.side)
                ForEach(key.entries) { entry in
                    DayKeyEntryView(entry: entry, isSpread: false)
                        .padding(.horizontal, OthersRow.side)
                }
                Spacer(minLength: 0)
            }
            .fills(measures.boxOfLine)
        } else {
            ForEach(cells, id: \.0.id) { entry, place in
                DayKeyEntryView(entry: entry, isSpread: true).fills(CGRect(place))
            }
        }
    }
}

import HoursScreen

/// The titles that the list makes, which are those near what is seen of it, each in its place.
///
/// A `LazyVStack` guesses how high the rows are that it has not made yet. With a title that is open
/// among them it guesses wrong, and then the list goes to a wrong place. Here each place is worked
/// out, so it is right whichever rows are there.
struct MadeTitles {
    /// A title in its place.
    struct Row: Identifiable {
        /// The title.
        let title: TitleRow
        /// How its texts share the row.
        let shape: TitleShape
        /// Its number among all rows, with those of the events above it.
        let number: Int
        /// From the top of the list to its own.
        let top: Double

        /// The name of the title, by which it stays the same row.
        var id: TitleRow.ID { title.id }
    }

    /// The titles, from the top to the bottom.
    let rows: [Row]
    /// Where the title that is open begins, or nil without one.
    let top: Double?
    /// From the head of the first of its events to the foot of the last one, or nil without one.
    let events: ClosedRange<Double>?
    /// How high the whole list is, as if no name below the rows that are made wrapped.
    let height: Double
    /// Where the texts of all rows stand.
    let grid: EventGrid
}

extension MadeTitles {
    /// Finds out which titles are made.
    ///
    /// The events of an open title do not count for what is near. They only move the titles below
    /// them, which have to be there while they give way.
    ///
    /// When a long title closes, those below the one that opens instead can rise by as much as is
    /// seen of the list. They have to be there before, because a row that is made on the way does
    /// not know where it comes from.
    ///
    /// - Parameters:
    ///   - events: All titles.
    ///   - places: The rows above each place that has to be there, without the events of an open
    ///     title.
    ///   - start: The rows above the place where a way begins, or could begin now.
    ///   - text: How much larger than by default the device shows text.
    ///   - widths: Measures the texts.
    @MainActor
    init(
        of events: OpenEvents,
        near places: [Int],
        from start: Int,
        text: Double,
        _ widths: TextWidths,
    ) {
        let (grid, titles) = (events.grid, events.page.titles.content ?? [])
        let near =
            places.map { Self.part(from: $0, height: grid.whole, of: grid) }
            + [Self.part(from: start, height: grid.whole + grid.whole, of: grid)]
        let end = near.map(\.upperBound).max() ?? 0
        let open = titles.firstIndex(where: \.isOpen)
        var (shapes, tops) = ([TitleShape](), [0.0])
        for (place, title) in titles.enumerated() {
            // The place of the open one is always known, because the list can go there.
            guard tops[place] < end || place <= open ?? -1 else { break }
            shapes.append(events.shape(of: title, text: text, widths))
            tops.append(tops[place] + grid.height(ofRow: shapes[place].lines))
        }
        let count = open.map { titles[$0].count } ?? 0
        rows = shapes.indices
            .filter { place in
                near.contains { $0.overlaps(tops[place]...tops[place + 1]) }
            }
            .map { place in
                let above = place > open ?? place ? count : 0
                return Row(
                    title: titles[place],
                    shape: shapes[place],
                    number: place + above,
                    top: tops[place] + Double(above) * grid.row,
                )
            }
        self.events = open.map { tops[$0 + 1]...(tops[$0 + 1] + Double(count) * grid.row) }
        top = open.map { tops[$0] }
        height = tops[shapes.count] + Double(titles.count - shapes.count + count) * grid.row
        self.grid = grid
    }

    /// Returns a part of the list with the rows that are ready above and below it.
    private static func part(
        from place: Int,
        height: Double,
        of grid: EventGrid,
    ) -> ClosedRange<Double> {
        let (top, ready) = (Double(place) * grid.row, Double(EventDesign.ready) * grid.row)
        return (top - ready)...(top + grid.row + height + ready)
    }

    /// Returns by how many rows the list is scrolled, without the events of the open title.
    ///
    /// - Parameter offset: How far it is scrolled.
    /// - Returns: The rows above, as if each had one line. Between the events of the open title it
    ///   is as if the list stood at the end of them.
    func rowsPassed(at offset: Double) -> Int {
        let hidden = events.map { events in
            min(max(offset - events.lowerBound, 0), events.upperBound - events.lowerBound)
        }
        return Int((offset - (hidden ?? 0)) / grid.row)
    }

    /// Returns how far the list is scrolled to show the title that is open.
    ///
    /// - Parameters:
    ///   - offset: How far the list is scrolled now.
    ///   - name: How many lines the name of the calendar takes above the list, or 0.
    /// - Returns: Only as far as needed to see the title with its events, and never beyond the end
    ///   of the list.
    func offset(from offset: Double, below name: Int) -> Double {
        let end = max(height - grid.room(below: name), 0)
        guard let top, let events else { return min(max(offset, 0), end) }
        let goal = grid.offset(from: offset, showing: top, to: events.upperBound, below: name)
        return min(max(goal, 0), end)
    }
}

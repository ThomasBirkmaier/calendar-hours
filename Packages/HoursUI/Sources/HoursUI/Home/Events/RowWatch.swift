import Observation

/// Knows by how many rows the list of titles is scrolled, without the events of an open title.
///
/// Only the rows read it. So nothing else is worked out anew when the list makes the next one, and
/// in most frames not even they are.
@MainActor
@Observable
final class RowWatch {
    /// The rows above what is seen now.
    private var passed = 0
    /// The rows above both ends of the way to an open title, or none while there is no such way.
    private var way: [Int] = []

    /// The rows above each place near which there have to be rows.
    var places: [Int] { way.isEmpty ? [passed] : way }

    /// Takes over how many rows have been passed, which is the same number in most frames.
    func pass(_ rows: Int) {
        if rows != passed { passed = rows }
    }

    /// Keeps the rows of both ends of a way, because on it they go there on their own.
    ///
    /// - Parameter rows: The rows above what is seen at its end.
    func go(to rows: Int) {
        way = [passed, rows]
    }

    /// Follows the list again, because it has arrived or a finger holds it.
    func arrive() {
        way = []
    }

    deinit {
        // Nothing has to be given back.
    }
}

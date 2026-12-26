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
    private var ends: [Int] = []
    /// The number of this way.
    private var number = 0

    /// The rows above each place near which there have to be rows.
    var places: [Int] { [passed] + ends }

    /// Takes over how many rows have been passed, which is the same number in most frames.
    func pass(_ rows: Int) {
        if rows != passed { passed = rows }
    }

    /// Keeps the rows of both ends of a way, because the rows go it little by little.
    ///
    /// - Parameter rows: The rows above what is seen at its end.
    /// - Returns: The number of the way.
    func go(to rows: Int) -> Int {
        number += 1
        ends = [passed, rows]
        return number
    }

    /// Lets go of a way at its end, unless another one has begun meanwhile.
    ///
    /// - Parameter way: Its number.
    func arrive(from way: Int) {
        if way == number { ends = [] }
    }

    deinit {
        // Nothing has to be given back.
    }
}

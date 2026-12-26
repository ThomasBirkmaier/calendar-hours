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
    /// The rows above the beginning of each way to an open title that is not over yet.
    private var ways: [Int] = []
    /// The number of the last way.
    private var number = 0

    /// The rows above each place near which there have to be rows.
    var places: [Int] { [passed] + ways }
    /// Whether the list has gone on by a row or more, also when no finger has moved it.
    var hasGoneOn: Bool { passed > 0 }
    /// The rows above the place where the first way has begun, or where one would begin now.
    var start: Int { ways.first ?? passed }

    /// Takes over how many rows have been passed, which is the same number in most frames.
    func pass(_ rows: Int) {
        if rows != passed { passed = rows }
    }

    /// Begins a way, and keeps the rows of its beginning until it ends, because they go it little
    /// by little.
    ///
    /// - Parameter rows: The rows above what is seen at its end.
    /// - Returns: The number of the way.
    func go(to rows: Int) -> Int {
        number += 1
        ways.append(passed)
        passed = rows
        return number
    }

    /// Lets go of the ways when the last one ends.
    ///
    /// - Parameter way: Its number.
    func arrive(from way: Int) {
        if way == number { ways = [] }
    }

    deinit {
        // Nothing has to be given back.
    }
}

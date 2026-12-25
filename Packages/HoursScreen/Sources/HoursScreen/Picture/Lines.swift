/// The heights of texts below one another, each of one or more lines.
struct Lines: Hashable {
    /// The height of a text of one line.
    let row: Double
    /// How much higher a text is with each further line.
    let line: Double
    /// From the middle of a line to its foot.
    let foot: Double

    /// From the top of a text to the foot of its first line.
    var firstFoot: Double { row.half + foot }

    /// Returns the height of texts with so many lines each.
    func height(of counts: [Int]) -> Double {
        counts.reduce(0) { $0 + row + Double($1 - 1) * line }
    }

    /// Returns how much of texts with so many lines each is seen in a room.
    ///
    /// That is all of them, or as much as ends with the foot of a line. When this line fades out,
    /// it is seen that the texts go on.
    func seen(of counts: [Int], in room: Double) -> Double {
        let height = height(of: counts)
        guard height > room else { return height }
        var top = 0.0
        var feet: [Double] = []
        for count in counts {
            feet += (0..<count).map { top + firstFoot + Double($0) * line }
            top += self.height(of: [count])
        }
        return feet.last { $0 <= room } ?? max(room, 0)
    }
}

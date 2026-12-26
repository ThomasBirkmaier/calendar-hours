import HoursCore
import HoursScreen

extension Place {
    /// Returns what lets the strip frame a longer time, or nil when there is none.
    ///
    /// A negative count leads to a shorter time.
    func step(longerBy count: Int) -> Step? {
        let units = Period.Unit.allCases
        guard let index = units.firstIndex(of: unit), units.indices.contains(index + count)
        else { return nil }
        return .frame(units[index + count])
    }
}

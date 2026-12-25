import HoursCore

extension Facts {
    /// Returns whether a day has a row in its opened week.
    ///
    /// As long as the day has not been read, it stays what it has been.
    func hasRow(_ day: Day) -> Bool {
        switch records(of: day...day) {
        case .known(let records): records.contains(where: \.hasRow)
        case .waiting: true
        case .nothing, .withheld: false
        }
    }
}

/// The account of a user in iCloud, which knows only the last value of each name.
struct CloudAccount {
    /// What it holds.
    private(set) var values = StoredValues()
    /// How often each value has changed, so that a device knows whether one is new.
    private(set) var changes: [StoredValues.Name: Int] = [:]

    /// Takes the value of a device in place of the one that was there.
    mutating func take(_ name: StoredValues.Name, from copy: StoredValues) {
        values.take(name, from: copy)
        changes[name, default: 0] += 1
    }
}

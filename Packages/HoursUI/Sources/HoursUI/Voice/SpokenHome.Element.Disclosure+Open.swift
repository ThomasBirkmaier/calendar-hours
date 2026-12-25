import HoursScreen

extension SpokenHome.Element.Disclosure {
    /// Returns the state of something that a tap opens and closes.
    static func of(isOpen: Bool) -> Self { isOpen ? .open : .closed }
}

#if os(macOS)
    import HoursCore
    import HoursScreen

    /// What takes the keys in the content of the window.
    enum ContentStop: Hashable {
        /// The weeks.
        case strip
        /// The days of the week, which are one stop for the Tab key.
        case days
        /// A figure, which is known by what it tells of.
        case figure(SpokenHome.Element.Subject)
        /// Any other button, which is known by what it asks for, or by nil when it only turns a
        /// page.
        case button(Tap?)

        private static let hoursOfWeek = Self.figure(.hours(.week))

        /// What gets the focus when this has gone, each one in case that those before it are not
        /// there.
        ///
        /// It is what this has become, or from days on site the hours of the same period. The
        /// hours of the week and its days stand for each other. The strip is always there.
        var heirs: [Self] {
            switch self {
            case .strip: [.strip]
            case .days: [.days, Self.hoursOfWeek, .strip]
            case Self.hoursOfWeek: [self, .days, .strip]
            case .figure(.onSite(let unit)): [self] + Self.figure(.hours(unit)).heirs
            case .figure, .button: [self, .strip]
            }
        }
    }
#endif

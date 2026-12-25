#if os(macOS)
    import HoursCore
    import HoursScreen

    extension Place {
        /// Whether the days behind an attendance rate are open.
        var showsDaysOnSite: Bool {
            switch open {
            case .attendance, .remaining: true
            default: false
            }
        }

        /// What shows the days behind the attendance rate of the period on the strip, or hides
        /// them.
        var stepToDaysOnSite: Step {
            if let open, showsDaysOnSite { .tap(open) } else { .tap(.attendance(unit)) }
        }
    }
#endif

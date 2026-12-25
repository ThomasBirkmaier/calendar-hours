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

        /// Returns what lets the strip frame periods of a length and keeps open what is open, now
        /// for that length, or nil when it does so already.
        func step(toFrame next: Period.Unit) -> Step? {
            guard next != unit else { return nil }
            switch open {
            // The hours of a week are not what stands there at rest, so the others close instead.
            case .hours, nil: return .tap(.hours(next == .week ? unit : next))
            case .attendance, .remaining: return .tap(.attendance(next))
            case .others: return .tap(.others(next))
            case .other(let calendar, _): return .tap(.other(calendar, next))
            case .settings: return nil
            }
        }
    }
#endif

import EventKit
import ObjectiveC

/// A calendar of an account “Home”, which only the settings of the system can make otherwise.
final class HomeCalendar: EKCalendar {
    /// The account.
    private final class Home: EKSource {
        override var title: String { "Home" }

        deinit {
            // Nothing has to be given back.
        }
    }

    override var source: EKSource? {
        get { class_createInstance(Home.self, 0) as? EKSource }
        set { super.source = newValue }
    }

    /// Moves a calendar into the account.
    static func make(from calendar: EKCalendar) -> EKCalendar {
        object_setClass(calendar, Self.self)
        return calendar
    }

    deinit {
        // Nothing has to be given back.
    }
}

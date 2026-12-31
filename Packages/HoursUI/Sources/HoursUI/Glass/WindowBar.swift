import HoursScreen
import Observation

/// What the bar of a window tells of the figures that the window shows.
///
/// The bar belongs to the system, which lays it out anew as a whole and measures the window with
/// it. This takes about as long as a picture may take. So while weeks race past, the bar keeps the
/// last one, and it names a week once that has stayed long enough to be read.
@MainActor
@Observable
final class WindowBar {
    /// How long a week stays under the cursor before the bar names it, in seconds.
    ///
    /// The digits of the figures roll from the same speed on, see `Session.rolls(at:)`.
    private static let pause = 0.25

    /// The figures of which the bar tells, or nil while there are none.
    private(set) var figures: HomeFigures?

    @ObservationIgnored
    private var wait: Task<Void, Never>?
    private let clock: any Clock<Duration>

    /// Creates a bar without figures.
    ///
    /// - Parameter clock: Measures how long a week stays under the cursor.
    init(clock: any Clock<Duration>) {
        self.clock = clock
    }

    /// Takes over the figures on show, or that there are none.
    ///
    /// Everything but another week is told at once.
    func show(_ next: HomeFigures?) {
        wait?.cancel()
        guard let next, let figures, next.week.name != figures.week.name else {
            figures = next
            return
        }
        wait = Task { [clock] in
            guard (try? await clock.sleep(for: .seconds(Self.pause))) != nil else { return }
            self.figures = next
        }
    }

    deinit {
        // Nothing has to be given back.
    }
}

import QuartzCore

/// Measures how the strip moves on a device and writes it to the log of the system.
///
/// Only a start with the option `measure` creates one. It asks the display for its highest rate all
/// the time, so what it writes says nothing about the battery. Whether the display really shows
/// each frame in time, only Instruments can tell.
@MainActor
final class StripMeter: NSObject {
    /// The rates of a fast display, in refreshes per second.
    private static let slowest: Float = 80
    private static let fastest: Float = 120

    private let clock = ContinuousClock()
    private var frames = FrameLog()
    /// When the finger came down that no drawing has answered yet.
    private var touch: ContinuousClock.Instant?

    /// Creates the meter and lets it listen to the display.
    override init() {
        super.init()
        let link = CADisplayLink.main(self, #selector(refresh))
        link?.preferredFrameRateRange = CAFrameRateRange(
            minimum: Self.slowest,
            maximum: Self.fastest,
            preferred: Self.fastest,
        )
        link?.add(to: .main, forMode: .common)
    }

    /// Notes a finger that came down some seconds ago.
    func touches(_ delay: Double) {
        touch = clock.now - .seconds(delay)
        write("touch reported after \(Duration.seconds(delay))")
    }

    /// Draws and notes how long that takes.
    func measure(_ paint: () -> Void) {
        frames.draw(for: clock.measure(paint) / .seconds(1))
        guard let touch else { return }
        self.touch = nil
        let delay = clock.now - touch
        write("touch drawn after \(delay)")
    }

    @objc
    private func refresh(_ link: CADisplayLink) {
        if let report = frames.refresh(at: link.timestamp) { write(report) }
    }

    deinit {
        // The link to the display holds the meter, so it lives as long as the app.
    }
}

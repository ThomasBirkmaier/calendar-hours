import CoreGraphics
import HoursScreen

extension Runner {
    private typealias Week = RunnerDesign.Week
    private typealias Month = RunnerDesign.Month
    private typealias Year = RunnerDesign.Year

    private static let widths = ZoomLength(week: Week.width, month: Month.width, year: Year.width)
    private static let radii = ZoomLength(
        week: Week.radius,
        month: Month.radius,
        year: Year.radius,
    )
    private static let rims = ZoomLength(week: Week.rim, month: Month.rim, year: Year.rim)
    private static let feet = ZoomLength(week: Week.foot, month: Month.foot, year: Year.foot)
    /// The space between the top of the strip and its own.
    private static let head = 4.5
    private static let half = 0.5

    /// Creates the runner over the cursor of a strip.
    init(at cursor: Double, on strip: Box, zoom: Double) {
        let width = Self.widths.value(at: zoom)
        let top = strip.top + Self.head
        let foot = strip.top + strip.height
        self.init(
            box: CGRect(
                x: cursor - width * Self.half,
                y: top,
                width: width,
                height: max(foot + Self.feet.value(at: zoom) - top, 0),
            ),
            radius: Self.radii.value(at: zoom),
            rim: Self.rims.value(at: zoom),
            base: foot,
        )
    }
}

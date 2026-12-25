import CoreGraphics
import HoursCore

/// Something of the opened week that goes because the sheet of a day covers a part of it.
struct CoveredBox: Equatable, Identifiable {
    /// The day whose row it is, or nil for the times above all days.
    let id: Day?
    /// Where it lies, with the lines between it and the days beside it.
    let box: CGRect

    /// Creates the box of something with the lines at its ends.
    init(id: Day?, _ box: CGRect) {
        self.id = id
        self.box = box.insetBy(dx: 0, dy: -SheetDesign.line)
    }
}

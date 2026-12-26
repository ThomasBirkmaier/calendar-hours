import Testing

@testable import HoursScreen

struct ArrangementTests {
    @Test(arguments: [
        (400.0, Arrangement.column), (679.5, .column), (680, .page), (1_039.5, .page),
        (1_040, .sheet), (2_560, .sheet),
    ])
    func `the width of a window chooses how its parts stand together`(
        width: Double,
        arrangement: Arrangement,
    ) {
        for height in [548.0, 1_348] {
            let size = Size(width: width, height: height)
            #expect(Room(size: size, hasTitleBar: true).arrangement == arrangement)
            // However wide a screen without a title bar is, it is a phone.
            #expect(Room(size: size).arrangement == .column)
        }
        #expect(arrangement.isWide == (arrangement != .column))
    }

    @Test(arguments: [
        (Arrangement.sheet, 1_024.0, Arrangement.sheet), (.sheet, 1_023.5, .page),
        (.sheet, 664, .column), (.page, 664, .page), (.page, 663.5, .column),
        (.page, 1_024, .page), (.column, 664, .column), (.column, 1_024, .page),
    ])
    func `an arrangement stays until the window is a little narrower than its limit`(
        last: Arrangement,
        width: Double,
        next: Arrangement,
    ) {
        #expect(Arrangement(width: width, after: last) == next)
    }
}

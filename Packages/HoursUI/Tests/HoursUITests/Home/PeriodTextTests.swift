import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The texts of month and year", .timeLimit(.minutes(1)))
struct PeriodTextTests {
    private let test: TestSession

    /// The last day of a year, when it has the longest figures, and a target with a fraction.
    init() async throws {
        test = try TestSession(on: Day(31, in: Month(12, of: 2_026))) { settings in
            let january = Month(1, of: 2_026)
            try? settings.setTarget(.seconds(38.7 * 3_600), from: january, at: .distantFuture)
        }
        await test.follow()
    }

    /// Returns whether some text of the picture is cut off, which is seen by the place of its “…”.
    ///
    /// - Parameter foot: How far down the picture counts, or nil for all that is above the strip.
    /// - Returns: Whether one is.
    /// - Throws: An error when the settings cannot be read.
    private func isCut(above foot: Double? = nil) throws -> Bool {
        let measures = test.measures
        let (width, height) = (Int(measures.width), Int(foot ?? measures.heights.strip))
        let view = try test.homeView().environment(\.textScale, measures.text)
        let modes = [Text.TruncationMode.head, .tail]
        let drawings = modes.map { mode in
            let drawing = Drawing(
                of: view.truncationMode(mode),
                on: .white,
                width: width,
                height: height,
            )
            return drawing.contents(of: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return drawings[0] != drawings[1]
    }

    @Test(arguments: [
        Size(width: 375, height: 667), Size(width: 375, height: 812),
        Size(width: 393, height: 852), Size(width: 440, height: 956),
    ])
    func `no figure is cut, whatever the size of the text was before`(size: Size) throws {
        for text in [1.12, 1.24, 1.35, 1] {
            let room = Room(size: size, text: text)
            // A list takes the place of the picture when the text is too large for it.
            guard room.fits else { continue }
            test.session.adapt(to: room, reducesMotion: false)
            #expect(try test.figures().year.hours.behindActual?.contains(".") == true)
            // Only the name of a calendar may end with “…” in its line.
            #expect(try !isCut(above: test.measures.heights.others), "at rest at \(text)")
            for unit in [Period.Unit.month, .year] {
                test.finish(.tap(.attendance(unit)))
                #expect(try !isCut(), "\(unit) at \(text)")
                test.finish(.back)
            }
        }
    }

    @Test
    func `the target of today comes only once the strip has left its place`() throws {
        test.finish(.tap(.hours(.week)))
        test.session.take(.tap(.hours(.year)))
        test.clock.go(on: 0.02)
        let isEarly = test.measures.narrowing > 0.5
        let early = try drawingOfNote()
        test.rest()
        #expect(isEarly && early.allSatisfy { $0 == 255 })
        #expect(try drawingOfNote().contains { $0 < 200 })
    }

    /// Returns what is painted of the words below the mark of today in the row of the year.
    private func drawingOfNote() throws -> [UInt8] {
        let (measures, figures) = (test.measures, try test.figures())
        let today = try #require(figures.year.upToToday)
        let view = Board {
            TargetToday(
                today: today,
                hasCommute: figures.year.hours.withCommute != nil,
                place: measures.year,
                measures: measures,
            )
        }
        return Drawing(of: view, on: .white, width: 440, height: 860)
            .contents(of: CGRect(x: 0, y: 0, width: 440, height: 860))
    }
}

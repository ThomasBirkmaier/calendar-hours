import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The time with the commute below opened hours")
struct WithCommuteTests {
    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Returns the words of a period, or nil without any.
    private static func words(of unit: Period.Unit, in test: TestSession) throws -> String? {
        let figures = try test.figures()
        return switch unit {
        case .week: figures.week.hours.withCommute
        case .month: figures.month.hours.withCommute
        case .year: figures.year.hours.withCommute
        }
    }

    /// Returns where the words of a period stand now.
    private static func place(of unit: Period.Unit, in test: TestSession) -> CommutePlace {
        let measures = test.measures
        return switch unit {
        case .week: measures.commute
        case .month: measures.month.commute
        case .year: measures.year.commute
        }
    }

    /// Returns whether something with the height of the words is painted on their foot.
    private static func isPainted(_ words: Period.Unit, in test: TestSession) throws -> Bool {
        let ground = TonePalette(.light, .standard).ground
        let drawing = Drawing(of: try test.homeView(), on: ground, width: 440, height: 860)
        let foot = place(of: words, in: test).foot
        let left = test.measures.columns.left
        // The digits and the letters of "with commute" side by side, without the space below them.
        return [0.0, 30, 60]
            .allSatisfy { start in
                let box = CGRect(x: left + start, y: foot - 9, width: 24, height: 9)
                return drawing.isPainted(in: box)
            }
    }

    @Test(arguments: Period.Unit.allCases)
    func `it stands on its foot below the hours that are open`(unit: Period.Unit) throws {
        #expect(try Self.words(of: unit, in: test) == nil)
        #expect(try !Self.isPainted(unit, in: test))
        test.finish(.tap(.hours(unit)))
        let words = try #require(try Self.words(of: unit, in: test))
        #expect(words.hasSuffix(" with commute"))
        #expect(Self.place(of: unit, in: test).opacity == 1)
        #expect(try Self.isPainted(unit, in: test))
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `it is not seen before its row has room for it`(unit: Period.Unit) {
        let columns = test.measures.columns
        let isSeen = {
            let place = Self.place(of: unit, in: test)
            let words = Board {
                WithCommute(
                    text: "42 with commute",
                    place: place,
                    columns: columns,
                    footOfName: nil,
                )
            }
            let drawing = Drawing(of: words, on: .white, width: 440, height: 860)
            return drawing.isPainted(
                in: CGRect(x: columns.left, y: place.foot - 9, width: 90, height: 9)
            )
        }
        #expect(!isSeen())
        test.finish(.tap(.hours(unit)))
        #expect(isSeen())
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `it gives way to what takes the place below the hours`(unit: Period.Unit) throws {
        test.finish(.tap(.hours(unit)))
        for open in [Place.Open.others(unit), .attendance(unit), .settings(nil)] {
            #expect(Self.place(of: unit, in: test).opacity == 1)
            test.finish(.tap(open))
            #expect(Self.place(of: unit, in: test).opacity == 0, "\(open)")
            #expect(try Self.words(of: unit, in: test) == nil)
            test.finish(.tap(.hours(.week)))
            test.finish(.tap(.hours(unit)))
        }
    }

    @Test(arguments: Period.Unit.allCases)
    func `without days on site there is neither the line nor its room`(
        unit: Period.Unit
    ) async throws {
        let bare = try TestSession { $0.countDaysOnSite(false) }
        await bare.follow()
        bare.finish(.tap(.hours(unit)))
        #expect(try Self.words(of: unit, in: bare) == nil)
        #expect(bare.measures.heightOfCommute == 0)
        #expect(Self.place(of: unit, in: bare).opacity == 0)
        test.finish(.tap(.hours(unit)))
        #expect(test.measures.heightOfCommute == 16)
    }

    @Test
    func `without a commute in the week its line stays empty`() throws {
        test.finish(.tap(.hours(.week)))
        let days = try #require(try test.drawing().rows.first).box.top
        // The next week has no events yet.
        test.finish(.move(1))
        #expect(try Self.words(of: .week, in: test) == nil)
        #expect(try !Self.isPainted(.week, in: test))
        #expect(try #require(try test.drawing().rows.first).box.top == days)
    }

    @Test
    func `it ends before the days on site`() {
        let columns = test.measures.columns
        let width = Drawing.width(
            of: Text(verbatim: "2,170.8 with commute")
                .lettering(HomeDesign.Size.note, .regular, .soft)
        )
        #expect(width < columns.hours - columns.left)
    }
}

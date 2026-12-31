import AppKit
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

/// Scratch: draws the widget of seven weeks into files.
@MainActor
@Suite("Pictures of the widget of seven weeks")
struct WidgetPictures {
    private let sketch = WidgetSketch()

    @Test
    func `the widget in every look`() async throws {
        let now = try await sketch.page()
        let back = try await sketch.page(back: 2)
        try sketch.draw("light", now, .light)
        try sketch.draw("dark", now, .dark)
        try sketch.draw("light-back", back, .light)
        try sketch.draw("dark-back", back, .dark)
        try sketch.draw("clear", now, .dark, .accented)
        try sketch.draw("clear-back", back, .dark, .accented)
        try sketch.draw("small-phone", now, .light, size: CGSize(width: 321, height: 324))
        try sketch.note("now", now)
        try sketch.note("back", back)
        #expect(now != back)
    }

    @Test
    func `the widget without some of its figures`() async throws {
        let without = try await sketch.page(site: false)
        try sketch.draw("no-site", without, .light)
        try sketch.draw("missing", await sketch.page(.missing), .light)
        try sketch.draw("denied", await sketch.page(access: .denied), .light)
        let aged = try await sketch.pages().first { $0.age != nil }
        let old = try #require(aged)
        try sketch.draw("old", old, .light)
        #expect(old.age != nil)
        let oldest = try #require(await sketch.pages(.missing).last)
        try sketch.draw("oldest", oldest, .light)
    }

    @Test
    func `a vacation of three weeks`() async throws {
        let now = try await sketch.page(earlier: 5)
        try sketch.draw("vacation", now, .light)
        let off = try await sketch.page(back: 3, earlier: 5)
        try sketch.draw("vacation-back", off, .light)
        try sketch.note("vacation", off)
        #expect(off.glass?.reasons.isEmpty == false)
    }

    @Test(arguments: 1...6)
    func `a week further back`(_ weeks: Int) async throws {
        let page = try await sketch.page(back: weeks)
        if page.glass?.reasons.isEmpty == false {
            try sketch.draw("back-\(weeks)", page, .light)
        }
        #expect(page.weeks.count == 7)
    }

    @Test
    func `the other large widget`() async throws {
        let page = try await sketch.page(form: .large)
        try sketch.draw("large", page, .light, shape: .large)
        #expect(page.weeks.count == 5)
    }
}

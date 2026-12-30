import AppKit
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

/// Scratch: draws the large widget into files.
@MainActor
@Suite("Pictures of the large widget")
struct WidgetPictures {
    private let sketch = WidgetSketch()

    @Test
    func `the large widget in every look`() async throws {
        let now = try await sketch.page()
        let back = try await sketch.page(back: 1)
        try sketch.draw("light", now, .light)
        try sketch.draw("dark", now, .dark)
        try sketch.draw("light-back", back, .light)
        try sketch.draw("dark-back", back, .dark)
        try sketch.draw("clear", back, .dark, .accented)
        try sketch.draw("small-phone", now, .light, size: CGSize(width: 321, height: 324))
        try sketch.note("now", now)
        try sketch.note("back", back)
        #expect(now != back)
    }

    @Test
    func `the large widget without some of its figures`() async throws {
        let without = try await sketch.page(site: false)
        try sketch.draw("no-site", without, .light)
        try sketch.draw("missing", await sketch.page(.missing), .light)
        try sketch.draw("denied", await sketch.page(access: .denied), .light)
        let aged = try await sketch.pages().first { $0.age != nil }
        let old = try #require(aged)
        try sketch.draw("old", old, .light)
        try sketch.note("no-site", without)
        #expect(old.age != nil)
    }

    @Test(arguments: 2...8)
    func `a week further back`(_ weeks: Int) async throws {
        let page = try await sketch.page(back: weeks)
        try sketch.note("back-\(weeks)", page)
        if page.glass?.reasons.isEmpty == false {
            try sketch.draw("back-\(weeks)", page, .light)
        }
        #expect(page.weeks.count > 1)
    }

    @Test
    func `the small and the medium widget`() async throws {
        let small = CGSize(width: 170, height: 170)
        let medium = CGSize(width: 364, height: 170)
        let glance = try await sketch.page(form: .small)
        let rows = try await sketch.page(form: .medium)
        try sketch.draw("small", glance, .light, size: small, shape: .small)
        try sketch.draw("small-clear", glance, .dark, .accented, size: small, shape: .small)
        try sketch.draw("medium", rows, .light, size: medium, shape: .medium)
        try sketch.draw("medium-clear", rows, .dark, .accented, size: medium, shape: .medium)
        #expect(glance != rows)
    }
}

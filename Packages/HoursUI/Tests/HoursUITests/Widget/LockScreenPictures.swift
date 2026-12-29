import Foundation
import HoursCore
import HoursScreen
import ImageIO
import SwiftUI
import Testing
import UniformTypeIdentifiers
import WidgetKit

@testable import HoursUI

@MainActor
struct LockScreenPicturesWidgetLook {
    private static let today = Day(14, in: Month(10, of: 2_026))

    @Test
    func `pictures of the widgets on the Lock Screen`() async throws {
        let folder = try #require(ProcessInfo.processInfo.environment["PICTURES"])
        for region in ["de_AT", "en_US"] {
            for (name, uses, gone) in [
                ("site", true, false), ("hours", false, false), ("missing", true, true),
            ] {
                let reader = try WidgetReader(on: Self.today, region: region) { settings in
                    settings.countDaysOnSite(uses)
                    if gone {
                        let old = CalendarDescription(title: "Days off", account: "Cloud")
                        settings.assign(.vacation, to: old, at: .distantFuture)
                    }
                }
                var pages: [WidgetPage] = []
                for form in [WidgetPage.Form.rectangle, .lockScreen, .roundMonth, .roundWeek] {
                    pages.append(try #require(await reader.timeline(form).entries.first).page)
                }
                let view = HStack(spacing: 38) {
                    WidgetView(page: pages[0], shape: .rectangle).frame(width: 158, height: 60)
                    ForEach(1..<4) { index in
                        WidgetView(page: pages[index], shape: .circle)
                            .frame(width: 60, height: 60)
                            .border(.white.opacity(0.15), width: 0.5)
                    }
                }
                .padding(20)
                .background(Color(red: 0.3, green: 0.33, blue: 0.63))
                .environment(\.colorScheme, .dark)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 3
                let image = try #require(renderer.cgImage)
                let file = URL(filePath: folder).appending(path: "\(region)-\(name).png")
                let target = try #require(
                    CGImageDestinationCreateWithURL(
                        file as CFURL, UTType.png.identifier as CFString, 1, nil
                    )
                )
                CGImageDestinationAddImage(target, image, nil)
                #expect(CGImageDestinationFinalize(target))
            }
        }
    }
}

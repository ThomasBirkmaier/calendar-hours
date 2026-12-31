import AppKit
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing
import WidgetKit

@testable import HoursUI

/// Scratch: reads invented calendars and draws a widget of them into a file.
@MainActor
struct WidgetSketch {
    private let today = Day(14, in: Month(10, of: 2_026))
    private let clock = DayClock(timeZone: .gmt)
    private let folder = ProcessInfo.processInfo.environment["PICTURES"] ?? "/tmp/pictures"

    private var noon: Date { clock.start(of: today) + 57_600 }

    func pages(
        _ kind: InventedSettings = .complete,
        back: Int? = nil,
        access: CalendarAccess = .granted,
        site: Bool = true,
        form: WidgetPage.Form = .sevenWeeks,
        earlier: Int = 0,
    ) async throws -> [WidgetPage] {
        var document = try kind.document(today: today)
        if !site { document.countDaysOnSite(false) }
        let settings = document
        let read = Period(.week, containing: today).advanced(by: -(back ?? 0) - earlier)
        let time = noon - Double(earlier) * 604_800
        let choice = back.map { _ in WeekChoice(read, at: time) }
        let moment = (time, clock)
        let reader = WidgetReader(
            source: InventedSource(today: today, access: access),
            settings: { settings },
            choice: { choice },
            now: { moment },
            formats: Formats(locale: Locale(identifier: "en_GB")),
        )
        return await reader.timeline(form).entries.map(\.page)
    }

    func page(
        _ kind: InventedSettings = .complete,
        back: Int? = nil,
        access: CalendarAccess = .granted,
        site: Bool = true,
        form: WidgetPage.Form = .sevenWeeks,
        earlier: Int = 0,
    ) async throws -> WidgetPage {
        let all = try await pages(
            kind,
            back: back,
            access: access,
            site: site,
            form: form,
            earlier: earlier,
        )
        return try #require(all.first)
    }

    func draw(
        _ name: String,
        _ page: WidgetPage,
        _ scheme: ColorScheme,
        _ mode: WidgetRenderingMode = .fullColor,
        size: CGSize = CGSize(width: 378, height: 394),
        shape: WidgetShape = .weeks,
    ) throws {
        let view = WidgetView(page: page, shape: shape)
            .frame(width: size.width, height: size.height)
            .background {
                RoundedRectangle(cornerRadius: 33, style: .continuous)
                    .fill(ground(scheme, mode, shape))
            }
            .clipShape(RoundedRectangle(cornerRadius: 33, style: .continuous))
            .padding(12)
            .background(scheme == .dark ? Color(white: 0.2) : Color(white: 0.75))
            .environment(\.colorScheme, scheme)
            .environment(\.widgetRenderingMode, mode)
            .environment(\.displayScale, 3)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        let bitmap = NSBitmapImageRep(cgImage: image)
        let data = try #require(bitmap.representation(using: .png, properties: [:]))
        try data.write(to: file("\(name).png"))
    }

    /// Writes down what VoiceOver says.
    func note(_ name: String, _ page: WidgetPage) throws {
        let lines = [page.spoken] + page.weeks.map(\.spoken) + page.rows.map(\.spoken)
        try lines.joined(separator: "\n")
            .write(to: file("\(name).txt"), atomically: true, encoding: .utf8)
    }

    private func file(_ name: String) throws -> URL {
        try FileManager.default.createDirectory(
            atPath: folder,
            withIntermediateDirectories: true,
        )
        return URL(fileURLWithPath: "\(folder)/\(name)")
    }

    private func ground(
        _ scheme: ColorScheme,
        _ mode: WidgetRenderingMode,
        _ shape: WidgetShape,
    ) -> AnyShapeStyle {
        let palette = TonePalette(scheme, .standard)
        if mode == .accented {
            let colors = [Color(white: 0.45), Color(red: 0.3, green: 0.36, blue: 0.45)]
            return AnyShapeStyle(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing,
                )
            )
        }
        return shape.isLarge
            ? AnyShapeStyle(LargeDesign.ground(palette)) : AnyShapeStyle(palette.card)
    }
}

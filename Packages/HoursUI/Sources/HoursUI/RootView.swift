import HoursDevice
import HoursScreen
import SwiftUI

/// The whole screen.
struct RootView: View {
    /// Everything that the space of the screen depends on.
    private struct Surroundings: Equatable {
        let size: CGSize
        let text: Double
        let density: Double
        let reducesMotion: Bool

        var room: Room {
            Room(size: Size(width: size.width, height: size.height), text: text, density: density)
        }
    }

    /// The run of the app that is shown.
    let session: Session
    @State
    private var size = CGSize.zero
    @ScaledMetric
    private var text = 1.0
    @Environment(\.displayScale)
    private var density
    @Environment(\.colorScheme)
    private var scheme
    @Environment(\.colorSchemeContrast)
    private var contrast
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion
    @Environment(\.scenePhase)
    private var phase
    @Environment(\.openURL)
    private var openURL

    private var surroundings: Surroundings {
        Surroundings(size: size, text: text, density: density, reducesMotion: reducesMotion)
    }

    /// The box for the notices, or nil when a list has them.
    private var boxOfNotices: CGRect? {
        let screen = session.screen
        guard screen.room.fits else { return nil }
        return CGRect(screen.room.notices(screen.pose(at: session.restsFrom)))
    }

    var body: some View {
        let palette = TonePalette(scheme, contrast)
        Group {
            if let page = session.missingAccess {
                NoAccessView(page: page, foot: boxOfNotices, take: take)
            } else {
                WeeksView(session: session, take: take)
            }
        }
        .environment(\.palette, palette)
        .environment(\.textScale, text)
        .environment(\.calendarColors, session.model.colors)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(palette.ground, ignoresSafeAreaEdges: .all)
        .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
        .onChange(of: surroundings, initial: true) { _, new in
            session.adapt(to: new.room, reducesMotion: new.reducesMotion)
        }
        .onChange(of: phase, initial: true) { session.comes(toFront: $1 == .active) }
        .task { await session.follow() }
    }

    private func take(_ tap: Tap) {
        session.take(tap) {
            if let page = URL.calendarAccess { openURL(page) }
        }
    }
}

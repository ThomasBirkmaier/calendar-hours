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
        let hasTitleBar: Bool

        var room: Room {
            Room(
                size: Size(width: size.width, height: size.height),
                text: text,
                density: density,
                hasTitleBar: hasTitleBar,
            )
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
    @Environment(WindowBar.self)
    private var bar: WindowBar?

    private var surroundings: Surroundings {
        Surroundings(
            size: size,
            text: text,
            density: density,
            reducesMotion: reducesMotion,
            hasTitleBar: bar != nil,
        )
    }

    /// The box for the notices, or nil when a list has them.
    private var boxOfNotices: CGRect? {
        let screen = session.screen
        return screen.room.fits ? CGRect(screen.room.noticesWithoutAccess) : nil
    }

    var body: some View {
        Group {
            if let page = session.missingAccess {
                NoAccessView(
                    page: page,
                    notices: bar == nil ? page.notices : [],
                    foot: boxOfNotices,
                    sizes: bar == nil ? .screen : .window,
                    take: take,
                )
            } else {
                WeeksView(session: session, take: take)
            }
        }
        .modifier(Look())
        .environment(\.calendarColors, session.model.colors)
        // Without a least size, the picture of a wider window would hold a narrower one open.
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .background(TonePalette(scheme, contrast).ground, ignoresSafeAreaEdges: .all)
        .modifier(DeletionAlert(session: session, isBeside: false))
        .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
        .onChange(of: surroundings, initial: true) { _, new in
            session.adapt(to: new.room, reducesMotion: new.reducesMotion)
        }
        .onChange(of: phase, initial: true) { session.comes(toFront: $1 == .active) }
        .task { await session.follow() }
    }

    private func take(_ tap: Tap) {
        session.take(tap, opening: openURL)
    }
}

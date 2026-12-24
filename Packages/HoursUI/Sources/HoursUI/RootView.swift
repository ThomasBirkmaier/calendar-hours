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
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion
    @Environment(\.scenePhase)
    private var phase

    private var surroundings: Surroundings {
        Surroundings(size: size, text: text, density: density, reducesMotion: reducesMotion)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.contentShape(.rect).gesture(PullGesture(report: session.drag))
            StripView(session: session).padding(.top, session.stripTop)
            PictureView(session: session).allowsHitTesting(false)
        }
        .gesture(PinchGesture(report: session.pinch))
        .overlay(alignment: .top) { AccessView(session: session) }
        .overlay(alignment: .bottom) { TimeBar(session: session) }
        .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
        .onChange(of: surroundings, initial: true) { _, new in
            session.adapt(to: new.room, reducesMotion: new.reducesMotion)
        }
        .onChange(of: phase, initial: true) { session.comes(toFront: $1 == .active) }
        .task { await session.follow() }
    }
}

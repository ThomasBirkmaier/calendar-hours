import Foundation
import QuartzCore
import UIKit

/// Scratch: turns the whole screen white and black.
///
/// The notes tell when, so that a film of the screen finds its place in their time.
@MainActor
enum WidgetLookFlash {
    private static let times = 3
    private static let seconds = 0.4

    /// Flashes in the app of the tests, which is in front as long as no test has left it.
    static func run(_ notes: WidgetLookNotes) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first else {
            notes.say("no flash, because the tests have no window")
            return
        }
        let page = UIViewController()
        let window = UIWindow(windowScene: scene)
        window.rootViewController = page
        window.windowLevel = .alert
        window.isHidden = false
        for _ in 0..<times {
            for (name, color) in [("white", UIColor.white), ("black", UIColor.black)] {
                page.view.backgroundColor = color
                CATransaction.flush()
                notes.say("flash \(name)")
                RunLoop.current.run(until: Date.now + seconds)
            }
        }
        window.isHidden = true
    }
}

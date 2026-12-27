import Foundation
import SwiftUI

/// Makes a group for assistive tools, unless the probe leaves it out.
struct Contained: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if ["2", "3"].contains(UserDefaults.standard.string(forKey: "probe")) {
            content
        } else {
            content.accessibilityElement(children: .contain)
        }
    }
}

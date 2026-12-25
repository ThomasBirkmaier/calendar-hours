import HoursScreen

#if os(iOS)
    import UIKit
#else
    import AppKit
#endif

extension SystemFont {
    /// Returns how many lines a text in the font of the system takes in a space of a width.
    static func lines(of runs: [TextRun], size: Double, in space: Double) -> Int {
        // With lines of the same height, a sign from another font counts no more than any other.
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = size
        paragraph.maximumLineHeight = size
        let text = NSMutableAttributedString()
        for run in runs {
            let attributes: [NSAttributedString.Key: Any] = [
                .font: monospacedDigitSystemFont(ofSize: size, weight: strength(of: run.weight)),
                .kern: run.kern, .paragraphStyle: paragraph,
            ]
            text.append(NSAttributedString(string: run.text, attributes: attributes))
        }
        let box = text.boundingRect(
            with: CGSize(width: space, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            context: nil,
        )
        return max(Int((box.height / size).rounded()), 1)
    }
}

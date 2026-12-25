#if os(macOS)
    import QuartzCore

    /// Calls for each picture of the display with the window that has the focus.
    final class DisplayTimer: NSObject, FrameTimer {
        private var link: CADisplayLink?
        private var start = 0.0
        private var frame: ((TimeInterval) -> Void)?

        func start(_ frame: @escaping (TimeInterval) -> Void) {
            stop()
            self.frame = frame
            start = CACurrentMediaTime()
            link = CADisplayLink.main(self, #selector(refresh))
            link?.add(to: .main, forMode: .common)
        }

        func stop() {
            // The link holds this timer until then.
            link?.invalidate()
            (link, frame) = (nil, nil)
        }

        @objc
        private func refresh(_ link: CADisplayLink) {
            frame?(max(link.targetTimestamp - start, 0))
        }

        deinit {
            // The link has gone by then.
        }
    }
#endif

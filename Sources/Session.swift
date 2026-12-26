import Foundation

@MainActor
final class Session {
    private(set) var process: Process?
    private(set) var start: Date?
    private(set) var end: Date?
    private(set) var failure: String?
    var changed: () -> Void = {}
    private var boundary: Timer?
    private(set) var untilUnplugged = false
    private(set) var level = 0
    var active: Bool { process != nil }

    func begin(end: Date?, unplugged: Bool, display: Bool) {
        untilUnplugged = unplugged
        launch(start: Date(), end: end, display: display)
    }

    func changeMode(display: Bool) {
        if let start { launch(start: start, end: end, display: display) }
    }

    private func launch(start: Date, end: Date?, display: Bool) {
        let child = Process()
        child.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        var args = [display ? "-di" : "-i", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        if let end {
            let remaining = Int(ceil(end.timeIntervalSinceNow))
            guard remaining > 0 else { stop(); return }
            args += ["-t", String(remaining)]
        }
        child.arguments = args
        child.terminationHandler = { [weak self] finished in
            Task { @MainActor in
                guard let self, self.process === finished else { return }
                let expired = self.end.map { $0.timeIntervalSinceNow <= 0.1 } ?? false
                self.stop(error: expired ? nil : "caffeinate stopped unexpectedly. Click to retry.")
            }
        }
        do { try child.run() } catch {
            stop(error: error.localizedDescription)
            return
        }
        releaseChild()
        process = child
        self.start = start
        self.end = end
        failure = nil
        synchronize()
    }

    // Only three intermediate updates and one expiry per timed session.
    func synchronize() {
        boundary?.invalidate()
        boundary = nil
        guard let start else { return }
        level = 4
        if let end {
            let now = Date()
            guard now < end else { stop(); return }
            let quarter = end.timeIntervalSince(start) / 4
            level = min(4, max(1, Int(ceil(end.timeIntervalSince(now) / quarter))))
            let next = end.addingTimeInterval(-Double(level - 1) * quarter)
            let timer = Timer(fire: next, interval: 0, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated { self?.synchronize() }
            }
            if level > 1 { timer.tolerance = min(2, quarter / 20) }
            RunLoop.main.add(timer, forMode: .common)
            boundary = timer
        }
        changed()
    }

    private func releaseChild() {
        boundary?.invalidate()
        boundary = nil
        let child = process
        process = nil
        if let child, child.isRunning { child.terminate() }
    }

    func stop(error: String? = nil) {
        releaseChild()
        start = nil
        end = nil
        level = 0
        untilUnplugged = false
        failure = error
        changed()
    }

    var status: String {
        guard let start else { return failure ?? "Off • Click to keep awake" }
        let seconds = max(0, Int(end.map { ceil($0.timeIntervalSinceNow) } ?? Date().timeIntervalSince(start)))
        let duration = String(format: "%d:%02d:%02d", seconds/3600, seconds/60%60, seconds%60)
        if untilUnplugged { return "Until unplugged • " + duration + " elapsed" }
        return duration + (end == nil ? " elapsed" : " remaining")
    }
}

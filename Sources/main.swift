import AppKit
import ServiceManagement

@MainActor
final class Gongfu: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let session = Session()
    var display: Bool {
        get { UserDefaults.standard.bool(forKey: "keepDisplayAwake") }
        set { UserDefaults.standard.set(newValue, forKey: "keepDisplayAwake") }
    }
    let power = PowerMonitor()
    var readPower = Power.read
    var threshold: Int {
        get { UserDefaults.standard.object(forKey: "batteryThreshold") as? Int ?? 20 }
        set { UserDefaults.standard.set(newValue, forKey: "batteryThreshold") }
    }
    private var animation: Timer?
    private var wasActive = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let button = item.button else { return }
        button.target = self
        button.action = #selector(click)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.addTrackingArea(NSTrackingArea(rect: .zero, options: [.activeAlways, .inVisibleRect, .mouseEnteredAndExited],
                                              owner: self, userInfo: nil))
        power.onChange = { [weak self] in self?.checkPower() }
        session.changed = { [weak self] in self?.refresh() }
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(wake),
            name: NSWorkspace.didWakeNotification, object: nil)
        refresh()
        #if CHECK
        Task { await runChecks(self) }
        #else
        if CommandLine.arguments.contains("--start-awake") { begin() }
        #endif
    }

    @objc func mouseEntered(with event: NSEvent) { updateTip() }
    @objc func mouseExited(with event: NSEvent) {}

    @objc func wake() {
        checkPower()
        session.synchronize()
    }

    func checkPower() {
        guard session.active else { return }
        if let reason = readPower().stopReason(untilUnplugged: session.untilUnplugged, threshold: threshold) {
            session.stop(error: reason)
        }
    }

    func begin(end: Date? = nil, unplugged: Bool = false) {
        let monitor = unplugged || threshold > 0
        power.listen(monitor)
        if monitor && !power.listening {
            session.stop(error: "Off • Power monitoring unavailable")
            return
        }
        if let reason = readPower().stopReason(untilUnplugged: unplugged, threshold: threshold) {
            session.stop(error: reason)
            return
        }
        session.begin(end: end, unplugged: unplugged, display: display)
    }

    @objc func untilUnplugged() { begin(unplugged: true) }

    @objc func custom() {
        if let deadline = CustomTimer.prompt() { begin(end: deadline) }
    }

    @objc func setThreshold(_ sender: NSMenuItem) {
        threshold = sender.tag
        if session.active {
            power.listen(session.untilUnplugged || threshold > 0)
            checkPower()
        } else { session.stop() }
    }

    @objc func click() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            guard let button = item.button else { return }
            makeMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.minY-4), in: button)
        } else { toggle() }
    }

    func toggle() {
        if session.active { session.stop() }
        else { begin() }
    }

    @objc func timed(_ sender: NSMenuItem) {
        begin(end: sender.tag == 0 ? nil : Date().addingTimeInterval(Double(sender.tag)))
    }

    @objc func switchMode() {
        display.toggle()
        session.changeMode(display: display)
    }

    func makeMenu() -> NSMenu {
        let menu = NSMenu()
        func add(_ title: String, _ action: Selector?, to parent: NSMenu = menu) -> NSMenuItem {
            let entry = parent.addItem(withTitle: title, action: action, keyEquivalent: "")
            entry.target = self
            return entry
        }
        _ = add(session.active ? session.status : (session.failure ?? "Gongfu"), nil)
        let durations = NSMenu()
        add("Keep Awake For", nil).submenu = durations
        for (name, minutes) in [("15 Minutes",15),("30 Minutes",30),("1 Hour",60),("2 Hours",120),("4 Hours",240),("Indefinitely",0)] {
            add(name, #selector(timed), to: durations).tag = minutes * 60
        }
        _ = add("Custom Timer…", #selector(custom), to: durations)
        let plugged = readPower().pluggedIn == true
        let unplug = add("Until Unplugged", plugged ? #selector(untilUnplugged) : nil, to: durations)
        unplug.state = session.untilUnplugged ? .on : .off
        unplug.toolTip = "Keep awake until the charger is disconnected."
        menu.addItem(.separator())
        let limits = NSMenu()
        add("Battery Protection", nil).submenu = limits
        _ = add("Stop on battery at or below", nil, to: limits)
        for limit in [10, 15, 20, 25, 30, 40, 50, 0] {
            let option = add(limit == 0 ? "Off" : "\(limit)%", #selector(setThreshold), to: limits)
            option.tag = limit
            option.state = threshold == limit ? .on : .off
        }
        add("Keep Display Awake", #selector(switchMode)).state = display ? .on : .off
        let status = SMAppService.mainApp.status
        let login = add(status == .requiresApproval ? "Approve Launch at Login…" : "Launch at Login", #selector(loginAction))
        login.state = status == .enabled ? .on : .off
        menu.addItem(.separator())
        _ = add("About Gongfu", #selector(about))
        add("Quit Gongfu", #selector(quit)).keyEquivalent = "q"
        return menu
    }

    @objc func loginAction() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() }
            else if service.status != .requiresApproval { try service.register() }
            if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
        }
    }

    @objc func about() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [.credits: NSAttributedString(string: "Click to toggle. Right-click for timers and settings.")])
    }
    @objc func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) { session.stop() }

    func updateTip() {
        let mode = display ? "Mac and display" : "Mac only"
        let tip = "Gongfu • " + (session.active ? mode + " • " : "") + session.status + "\nRight-click for timers and settings"
        item.button?.toolTip = tip
        item.button?.setAccessibilityLabel(tip)
    }

    func refresh() {
        if !session.active { power.listen(false) }
        animation?.invalidate()
        updateTip()
        let active = session.active
        item.button?.image = Cup.image(level: session.level)
        defer { wasActive = active }
        guard active else { return }
        guard !wasActive, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { return }
        item.button?.image = Cup.image(level: session.level, progress: 0)
        let began = ProcessInfo.processInfo.systemUptime
        animation = Timer.scheduledTimer(withTimeInterval: 1/24, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                let t = (ProcessInfo.processInfo.systemUptime - began) / 0.85
                if t >= 1 { self?.animation?.invalidate() }
                guard let self else { return }
                self.item.button?.image = Cup.image(level: self.session.level, progress: t < 1 ? t : nil)
            }
        }
    }
}

let app = NSApplication.shared
let delegate = Gongfu()
app.delegate = delegate
app.run()

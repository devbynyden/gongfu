import AppKit

@MainActor func runChecks(_ app: Gongfu) async {
    func pause(_ ms: UInt64 = 350) async { try? await Task.sleep(nanoseconds: ms * 1_000_000) }
    let s = app.session
    func verify(_ display: Bool) {
        let p = Process()
        let pipe = Pipe()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        p.arguments = ["-g","assertions"]
        p.standardOutput = pipe
        try! p.run()
        let result = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        let lines = result.split(separator: "\n").filter { $0.contains("pid \(s.process!.processIdentifier)(caffeinate)") }
        print(lines)
        precondition(lines.contains { $0.contains("PreventUserIdleSystemSleep") })
        precondition(lines.contains { $0.contains("PreventUserIdleDisplaySleep") } == display)
    }
    precondition(!s.active && !app.display)
    print("System power:", Power.read())
    precondition(!app.power.listening && app.threshold == 20)
    let now = Date()
    for (input, minutes) in [("1h 30m",90),("90",90),("90m",90),("2h",120),("168h",10080)] {
        precondition(CustomTimer.deadline(input, now: now) == now.addingTimeInterval(Double(minutes * 60)))
    }
    for input in ["", "h", "m", "0", "-2", "0m", "168h1m", "99999999999999999999h", "24:00", "12:90","11:5"] {
        precondition(CustomTimer.deadline(input, now: now) == nil)
    }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let evening = Date(timeIntervalSince1970: 23*3600)
    precondition(CustomTimer.deadline("00:15", now: evening, calendar: calendar) == evening.addingTimeInterval(4500))
    let ac = Power(pluggedIn: true, percent: 9)
    let low = Power(pluggedIn: false, percent: 20)
    let high = Power(pluggedIn: false, percent: 80)
    app.readPower = { ac }
    app.untilUnplugged()
    precondition(s.active && s.untilUnplugged && app.power.listening)
    app.switchMode()
    precondition(s.untilUnplugged)
    app.switchMode()
    app.readPower = { high }
    app.power.onChange()
    precondition(!s.active && !app.power.listening)
    app.untilUnplugged()
    precondition(!s.active)
    app.begin()
    precondition(s.active)
    app.readPower = { low }
    app.power.onChange()
    precondition(!s.active && !app.power.listening)
    app.begin()
    precondition(!s.active)
    let threshold = NSMenuItem()
    threshold.tag = 0
    app.setThreshold(threshold)
    app.begin()
    precondition(s.active && !app.power.listening)
    threshold.tag = 25
    app.setThreshold(threshold)
    precondition(!s.active && !app.power.listening)
    UserDefaults.standard.removeObject(forKey: "batteryThreshold")
    app.readPower = { ac }
    app.begin(end: Date().addingTimeInterval(4))
    precondition(s.level == 4)
    for expected in [3, 2, 1, 0] {
        await pause(expected == 3 ? 1250 : 1000)
        precondition(s.level == expected)
    }
    precondition(!s.active && !app.power.listening)
    print("Custom dates, power transitions and all four levels passed")
    let other = Process()
    other.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
    other.arguments = ["-i","-t","30"]
    try! other.run()
    app.toggle()
    await pause()
    verify(false)
    precondition(app.item.button?.toolTip?.contains("elapsed") == true)
    let first = s.process!
    app.toggle()
    await pause()
    precondition(!first.isRunning && !s.active && other.isRunning)
    let entry = NSMenuItem()
    entry.tag = 3
    app.timed(entry)
    let deadline = s.end!
    await pause()
    app.switchMode()
    await pause()
    verify(true)
    precondition(s.end == deadline && app.item.button?.toolTip?.contains("remaining") == true)
    app.switchMode()
    await pause(2800)
    precondition(!s.active && s.failure == nil)
    app.toggle()
    await pause()
    s.process!.terminate()
    await pause()
    precondition(!s.active && s.failure != nil && other.isRunning)
    other.terminate()
    app.toggle()
    let last = s.process!
    app.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
    await pause()
    precondition(!last.isRunning && !s.active)
    UserDefaults.standard.removeObject(forKey: "keepDisplayAwake")
    print("Gongfu checks passed")
    NSApp.terminate(nil)
}

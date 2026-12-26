import AppKit

enum CustomTimer {
    static func deadline(_ input: String, now: Date, calendar: Calendar = .current) -> Date? {
        let text = input.lowercased().filter { !$0.isWhitespace }
        func number(_ s: Substring) -> Int? {
            guard !s.isEmpty, s.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
            return Int(s)
        }
        if text.contains(":") {
            let parts = text.split(separator: ":", omittingEmptySubsequences: false)
            guard parts.count == 2, parts[0].count <= 2, parts[1].count == 2,
                  let hour = number(parts[0]), hour < 24, let minute = number(parts[1]), minute < 60 else { return nil }
            return calendar.nextDate(after: now, matching: DateComponents(hour: hour, minute: minute, second: 0),
                                     matchingPolicy: .strict)
        }
        let pieces = text.split(separator: "h", omittingEmptySubsequences: false)
        guard pieces.count <= 2, var tail = pieces.last else { return nil }
        var minutes = 0
        if pieces.count == 2 {
            guard let hours = number(pieces[0]), hours <= 168 else { return nil }
            minutes = hours * 60
        }
        if !tail.isEmpty {
            if tail.last == "m" { tail = tail.dropLast() }
            guard let m = number(tail), m <= 10080 else { return nil }
            minutes += m
        }
        guard (1...10080).contains(minutes) else { return nil }
        return now.addingTimeInterval(Double(minutes * 60))
    }

    @MainActor static func prompt() -> Date? {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Custom Timer"
        alert.informativeText = "Enter a duration (90m or 1h 30m) or the next local time in 24-hour format (17:30). Durations can be up to 7 days."
        let field = NSTextField(string: "")
        field.placeholderString = "1h 30m"
        field.frame.size = NSSize(width: 290, height: 26)
        field.setAccessibilityLabel("Duration or end time")
        alert.accessoryView = field
        alert.addButton(withTitle: "Start")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        while alert.runModal() == .alertFirstButtonReturn {
            if let date = deadline(field.stringValue, now: Date()) { return date }
            alert.messageText = "Enter a valid duration or time"
            field.selectText(nil)
        }
        return nil
    }
}

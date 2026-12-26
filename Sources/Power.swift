import Foundation
import IOKit.ps

struct Power {
    let pluggedIn: Bool?
    let percent: Int?

    static func read() -> Power {
        let unknown = Power(pluggedIn: nil, percent: nil)
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef]
        else { return unknown }
        for source in list {
            guard let info = IOPSGetPowerSourceDescription(snapshot, source)?.takeUnretainedValue() as? [String: Any],
                  info[kIOPSTypeKey] as? String == kIOPSInternalBatteryType else { continue }
            let connected: Bool?
            switch info[kIOPSPowerSourceStateKey] as? String {
            case kIOPSACPowerValue: connected = true
            case kIOPSBatteryPowerValue: connected = false
            default: connected = nil
            }
            guard let current = info[kIOPSCurrentCapacityKey] as? Int,
                  let max = info[kIOPSMaxCapacityKey] as? Int, max > 0, (0...max).contains(current)
            else { return Power(pluggedIn: connected, percent: nil) }
            return Power(pluggedIn: connected, percent: current * 100 / max)
        }
        return unknown
    }

    func stopReason(untilUnplugged: Bool, threshold: Int) -> String? {
        if untilUnplugged && pluggedIn != true {
            return "Off • Until Unplugged requires a connected charger."
        }
        if pluggedIn == false, threshold > 0, let percent, percent <= threshold {
            return "Off • Battery at \(percent)%. Connect power or change Battery Protection."
        }
        return nil
    }
}

@MainActor
final class PowerMonitor {
    private var source: CFRunLoopSource?
    var onChange: () -> Void = {}
    var listening: Bool { source != nil }

    func listen(_ enabled: Bool) {
        guard enabled != listening else { return }
        if !enabled {
            if let source { CFRunLoopSourceInvalidate(source) }
            source = nil
            return
        }
        // The delegate owns this monitor through termination. Delivery is on the main run loop.
        source = IOPSNotificationCreateRunLoopSource({ context in
            guard let context else { return }
            MainActor.assumeIsolated {
                Unmanaged<PowerMonitor>.fromOpaque(context).takeUnretainedValue().onChange()
            }
        }, Unmanaged.passUnretained(self).toOpaque())?.takeRetainedValue()
        if let source { CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes) }
    }
}

import AppKit

enum Cup {
    static func image(level: Int, progress: CGFloat? = nil) -> NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 20), flipped: false) { _ in
            draw(level: level, progress: progress)
            return true
        }
        image.isTemplate = true
        return image
    }

    static func draw(level: Int, progress: CGFloat? = nil, ink: NSColor = .black) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.saveGState()
        defer { context.restoreGState() }
        ink.set()
        let bowl = NSBezierPath()
        bowl.move(to: .init(x: 2, y: 10))
        bowl.line(to: .init(x: 18, y: 10))
        bowl.curve(to: .init(x: 12, y: 3.6), controlPoint1: .init(x: 16, y: 8.7), controlPoint2: .init(x: 16, y: 4.7))
        bowl.line(to: .init(x: 8, y: 3.6))
        bowl.curve(to: .init(x: 2, y: 10), controlPoint1: .init(x: 4, y: 4.7), controlPoint2: .init(x: 4, y: 8.7))
        bowl.close()
        bowl.lineJoinStyle = .round
        bowl.lineWidth = 1.45
        if level > 0 {
            context.saveGState()
            bowl.addClip()
            NSRect(x: 0, y: 0, width: 20, height: 3.6 + 1.6 * CGFloat(level)).fill()
            context.restoreGState()
        }
        bowl.stroke()

        func arc(from left: CGFloat, to right: CGFloat, y: CGFloat, controlY: CGFloat) {
            let path = NSBezierPath()
            path.move(to: .init(x: left, y: y))
            path.curve(to: .init(x: right, y: y), controlPoint1: .init(x: left+3, y: controlY),
                       controlPoint2: .init(x: right-3, y: controlY))
            path.lineWidth = 1.4
            path.lineCapStyle = .round
            path.stroke()
        }
        arc(from: 2.4, to: 17.6, y: 2.4, controlY: 0.65)

        // Pivot the lid about the left edge, then let steam escape on the right.
        let t = level > 0 ? (progress ?? 1) : 0
        let lift = 1 - pow(max(0, 1 - 2*t), 3)
        context.saveGState()
        context.translateBy(x: 10, y: 12 + 1.6*lift)
        context.rotate(by: 0.26*lift)
        context.translateBy(x: -10, y: -12)
        arc(from: 4, to: 16, y: 11.8, controlY: 14.4)
        NSBezierPath(roundedRect: .init(x: 9.05, y: 13, width: 1.9, height: 3), xRadius: 0.9, yRadius: 0.9).fill()
        NSBezierPath(roundedRect: .init(x: 7.925, y: 14.925, width: 4.15, height: 1.55), xRadius: 0.775, yRadius: 0.775).fill()
        context.restoreGState()

        guard t > 0.2, t < 1 else { return }
        let puff = (t - 0.2) / 0.8
        ink.withAlphaComponent(sin(.pi * puff)).setStroke()
        let y = 11.8 + puff * 4
        let steam = NSBezierPath()
        steam.move(to: .init(x: 17.6, y: y))
        steam.curve(to: .init(x: 17.8, y: y+3), controlPoint1: .init(x: 19, y: y+1),
                    controlPoint2: .init(x: 16.4, y: y+2))
        steam.lineCapStyle = .round
        steam.lineWidth = 1.2
        steam.stroke()
    }
}

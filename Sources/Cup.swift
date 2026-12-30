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
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.setLineWidth(1.35)

        // The saucer is behind the foot. Leave the middle open for the tea.
        context.move(to: CGPoint(x: 4.7, y: 4.9))
        context.addCurve(to: CGPoint(x: 15.3, y: 4.9),
                         control1: CGPoint(x: -8, y: 0.3), control2: CGPoint(x: 28, y: 0.3))
        context.strokePath()

        let bowl = CGMutablePath()
        bowl.move(to: CGPoint(x: 1.65, y: 10.8))
        bowl.addCurve(to: CGPoint(x: 18.35, y: 10.8),
                      control1: CGPoint(x: 4, y: 8.95), control2: CGPoint(x: 16, y: 8.95))
        bowl.addCurve(to: CGPoint(x: 12.35, y: 3.55),
                      control1: CGPoint(x: 16.1, y: 9.2), control2: CGPoint(x: 16.6, y: 5.2))
        bowl.addQuadCurve(to: CGPoint(x: 7.65, y: 3.55), control: CGPoint(x: 10, y: 3.05))
        bowl.addCurve(to: CGPoint(x: 1.65, y: 10.8),
                      control1: CGPoint(x: 3.4, y: 5.2), control2: CGPoint(x: 3.9, y: 9.2))
        bowl.closeSubpath()
        if level > 0 {
            context.saveGState()
            context.addPath(bowl)
            context.clip()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: level == 4 ? 11 : 3.45 + CGFloat(level)*1.45))
            context.restoreGState()
        }
        context.addPath(bowl)
        context.strokePath()

        // Keep the lid slightly tilted at rest and lift it when brewing.
        let t = level > 0 ? (progress ?? 1) : 0
        let lift = 1 - pow(max(0, 1 - 2*t), 3)
        context.saveGState()
        context.translateBy(x: 3.4, y: 11.05)
        context.rotate(by: 0.17 + lift*0.18)
        context.move(to: .zero)
        context.addCurve(to: CGPoint(x: 13.9, y: 0),
                         control1: CGPoint(x: 2.8, y: 4.05), control2: CGPoint(x: 10.3, y: 4.6))
        context.addQuadCurve(to: .zero, control: CGPoint(x: 7.4, y: 0.75))
        context.strokePath()
        context.setLineWidth(1.8)
        context.move(to: CGPoint(x: 7, y: 3.3))
        context.addLine(to: CGPoint(x: 7, y: 5))
        context.strokePath()
        context.fillEllipse(in: CGRect(x: 4.9, y: 4.55, width: 4.2, height: 1.85))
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

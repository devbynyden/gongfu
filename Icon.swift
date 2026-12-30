import AppKit

@main struct Icon {
    static func main() throws {
        guard CommandLine.arguments.count == 3 else {
            throw CocoaError(.fileReadInvalidFileName)
        }
        let source = URL(fileURLWithPath: CommandLine.arguments[1])
        let output = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
        guard let art = NSImage(contentsOf: source) else {
            throw CocoaError(.fileReadCorruptFile, userInfo: [NSURLErrorKey: source])
        }
        for size in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let suffix = scale == 1 ? "" : "@2x"
                let name = "icon_\(size)x\(size)\(suffix).png"
                try render(art, pixels: size * scale).write(to: output.appendingPathComponent(name))
            }
        }
    }

    static func render(_ art: NSImage, pixels: Int) throws -> Data {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
            bytesPerRow: 0, bitsPerPixel: 0
        ), let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else {
            throw CocoaError(.fileWriteUnknown)
        }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = graphics
        let ctx = graphics.cgContext
        // Preserve the original tile geometry in a 100 point square.
        let unit = CGFloat(pixels) / 100
        ctx.scaleBy(x: unit, y: unit)
        let rect = NSRect(x: 9, y: 9, width: 82, height: 82)
        let tile = NSBezierPath(roundedRect: rect, xRadius: 19, yRadius: 19)
        ctx.saveGState()
        ctx.setShadow(offset: .init(width: 0, height: -1.6 * unit), blur: 2.6 * unit,
                      color: NSColor.black.withAlphaComponent(0.32).cgColor)
        NSColor.white.setFill()
        tile.fill()
        ctx.restoreGState()
        tile.addClip()
        graphics.imageInterpolation = .high
        art.draw(in: rect)
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return png
    }
}

import AppKit

@main struct Icon {
    // Artwork is drawn in a 100 point square, with the origin at bottom left.
    static func paint(_ ctx: CGContext, pixels: Int) {
        typealias Path = NSBezierPath
        let small = pixels <= 32
        func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
            NSColor(srgbRed: CGFloat(hex >> 16)/255, green: CGFloat(hex >> 8 & 255)/255,
                    blue: CGFloat(hex & 255)/255, alpha: alpha)
        }
        func shade(_ path: Path, _ colors: [Int], _ angle: CGFloat = 0) {
            NSGradient(colors: colors.map { color($0) })!.draw(in: path, angle: angle)
        }
        func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
            Path(ovalIn: NSRect(x:x, y:y, width:w, height:h))
        }
        func line(_ p: Path, _ hex: Int, _ width: CGFloat, _ alpha: CGFloat = 1) {
            color(hex, alpha).setStroke()
            p.lineWidth = width
            p.lineCapStyle = .round
            p.stroke()
        }
        func arc(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ drop: CGFloat) -> Path {
            let path = Path()
            path.move(to: .init(x:x,y:y))
            path.curve(to: .init(x:x+width,y:y), controlPoint1: .init(x:x+width*0.16,y:y-drop),
                       controlPoint2: .init(x:x+width*0.84,y:y-drop))
            return path
        }
        let porcelain = [0xc6c5cc,0xfffcf2,0xfff9ea,0xe5ddd7,0xaaaac0,0xe7dcd5]
        let gold = [0xab571d,0xffdf85,0xffefb7,0xd18a33,0xffce73]
        let tile = Path(roundedRect: .init(x:9,y:9,width:82,height:82), xRadius:19, yRadius:19)
        let unit = CGFloat(pixels)/100
        ctx.saveGState()
        ctx.setShadow(offset: .init(width:0,height:-1.6*unit), blur:2.6*unit, color:color(0x080c20,0.38).cgColor)
        color(0x10183a).setFill()
        tile.fill()
        ctx.restoreGState()
        shade(tile, [0x4766a4,0x233d78,0x12244c,0x091329], -67)
        line(tile, 0x93bfff, 0.55, 0.35)

        // Saucer and recessed foot.
        ctx.saveGState()
        ctx.setShadow(offset: .init(width:0,height:-2*unit), blur:2.6*unit, color:color(0x000317,0.8).cgColor)
        shade(oval(20,19,60,11), [0xadb4cc,0xfffbee,0xdcd6d5,0xa6a6bc], -90)
        ctx.restoreGState()
        shade(oval(20,22,60,9), [0xc3b9b8,0xfff8ec,0xfef5df], 90)
        if !small { line(oval(20,22,60,9),0xf5c378,0.55) }
        shade(oval(25,23,50,6),[0xe0cdb6,0x75647d,0x5e5979,0xcac1ba])
        shade(Path(roundedRect:.init(x:38,y:24,width:24,height:7),xRadius:1.6,yRadius:1.6),porcelain)

        // Flared bowl, cobalt bands and amber tea.
        let bowl = Path()
        bowl.move(to:.init(x:17,y:54))
        bowl.curve(to:.init(x:50,y:26),controlPoint1:.init(x:26,y:46),controlPoint2:.init(x:25,y:26))
        bowl.curve(to:.init(x:83,y:54),controlPoint1:.init(x:75,y:26),controlPoint2:.init(x:74,y:46))
        bowl.close()
        shade(bowl,porcelain)
        ctx.saveGState()
        bowl.addClip()
        shade(bowl, [0xFDF8EE,0xece2d2,0xbcafab], -90)
        NSGradient(colors: [color(0x7680a8,0.4),color(0xffffff,0.68),color(0xffffff,0.1),color(0x3c477e,0.42),color(0xffefd7,0.35)])!.draw(in:bowl,angle:0)
        if pixels >= 48 {
            line(arc(18,50,64,9),0x274686,1.25)
            line(arc(18,48,64,9),0x395294,0.48)
            line(arc(30,32,40,4.3),0x344c89,0.9)
        }
        ctx.restoreGState()
        shade(oval(17,48,66,12),porcelain)
        shade(oval(19,49.5,62,9.5),[0x998686,0xe2c8a9],-90)
        shade(oval(21,49.6,58,8),[0x67240a,0xc75b0c,0xffb523],-90)
        if !small {
            line(oval(17,48,66,12),0xffd791,0.6)
            line(arc(56,52,15,1.1),0xffe6a1,0.7)
        }

        // Tilted lid and hollow porcelain finial.
        ctx.saveGState()
        ctx.translateBy(x:48,y:63)
        ctx.rotate(by:0.255)
        let lid = Path()
        lid.move(to:.init(x:-28,y:0))
        lid.curve(to:.init(x:28,y:0),controlPoint1:.init(x:-19,y:14),controlPoint2:.init(x:19,y:14))
        lid.curve(to:.init(x:-28,y:0),controlPoint1:.init(x:19,y:-3),controlPoint2:.init(x:-19,y:-3))
        shade(lid,porcelain)
        if !small { line(arc(-25,3,50,3),0x244882,1.1) }
        shade(oval(-28,-3,56,4),gold)
        shade(oval(-25,-2.8,50,2.4),[0x735051,0x473749,0x94613a])
        let knob = Path()
        knob.move(to:.init(x:-8,y:16))
        knob.line(to:.init(x:-4.8,y:9.5))
        knob.curve(to:.init(x:4.8,y:9.5),controlPoint1:.init(x:-3,y:8),controlPoint2:.init(x:3,y:8))
        knob.line(to:.init(x:8,y:16))
        shade(knob,porcelain)
        shade(oval(-8,14.4,16,3.2),gold)
        shade(oval(-6.3,15,12.6,2.1),[0x66566b,0xcdab83],-90)
        ctx.restoreGState()
    }

    static func main() throws {
        for size in [16,32,128,256,512] {
            for scale in [1,2] {
                let pixels = size * scale
                let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
                let ctx = NSGraphicsContext.current!.cgContext
                ctx.scaleBy(x: CGFloat(pixels)/100, y: CGFloat(pixels)/100)
                paint(ctx, pixels: pixels)
                NSGraphicsContext.restoreGraphicsState()
                let suffix = scale == 1 ? "" : "@2x"
                try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "build/Gongfu.iconset/icon_\(size)x\(size)\(suffix).png"))
            }
        }
    }
}

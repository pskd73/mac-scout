// Draws the installer window's background: swift background.swift out.png scale
//
// Finder writes the icon labels in black or white depending on the Mac's appearance, and the
// background can't tell which. Behind the labels it's a middle gray on purpose, so both are readable.
import AppKit
// Taller than the window shows, so no edge appears whatever the title bar's height.
let W = 640.0, H = 400.0
let scale = Double(CommandLine.arguments[2])!
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale),
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
// Measure from the top left, like Finder's icon positions.
let flip = NSAffineTransform()
flip.translateX(by: 0, yBy: H); flip.scaleX(by: 1, yBy: -1); flip.concat()

func rgb(_ hex: Int, _ a: Double = 1) -> NSColor {
    NSColor(deviceRed: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255,
            blue: Double(hex & 255) / 255, alpha: a)
}
NSGradient(colorsAndLocations: (rgb(0x25272e), 0), (rgb(0x747985), 0.68), (rgb(0x848995), 1))!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: 90)

// Faint lens rings spreading from the app.
for i in 1...7 {
    let r = 70.0 + Double(i) * 62
    let ring = NSBezierPath(ovalIn: NSRect(x: 170 - r, y: 205 - r, width: 2 * r, height: 2 * r))
    ring.lineWidth = 1.5
    rgb(0xffffff, 0.10 - Double(i) * 0.011).setStroke()
    ring.stroke()
}

// Text is drawn upright by flipping back around its own line.
func text(_ s: String, _ font: NSFont, _ color: NSColor, top: Double) {
    let str = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color])
    let size = str.size()
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: (W - size.width) / 2, yBy: top + size.height); t.scaleX(by: 1, yBy: -1); t.concat()
    str.draw(at: .zero)
    NSGraphicsContext.restoreGraphicsState()
}
text("Mac Scout", .systemFont(ofSize: 28, weight: .bold), .white, top: 34)
text("Drag the app into Applications to install it", .systemFont(ofSize: 13), rgb(0xffffff, 0.92), top: 72)

let arrow = NSBezierPath()
arrow.move(to: NSPoint(x: 276, y: 205)); arrow.line(to: NSPoint(x: 362, y: 205))
arrow.move(to: NSPoint(x: 342, y: 185)); arrow.line(to: NSPoint(x: 363, y: 205)); arrow.line(to: NSPoint(x: 342, y: 225))
arrow.lineWidth = 7; arrow.lineCapStyle = .round; arrow.lineJoinStyle = .round
NSColor.white.setStroke(); arrow.stroke()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))

// Draws the app icon: swift icon.swift out.png
import AppKit
let px = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let plate = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
NSGradient(starting: NSColor(red: 0.86, green: 0.15, blue: 0.15, alpha: 1),
           ending: NSColor(red: 0.45, green: 0.04, blue: 0.08, alpha: 1))!.draw(in: plate, angle: -90)
NSColor.white.setStroke()
let lens = NSBezierPath(ovalIn: NSRect(x: 290, y: 400, width: 330, height: 330))
lens.lineWidth = 64; lens.stroke()
let handle = NSBezierPath()
handle.move(to: NSPoint(x: 580, y: 440)); handle.line(to: NSPoint(x: 730, y: 290))
handle.lineWidth = 84; handle.lineCapStyle = .round; handle.stroke()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))

#!/usr/bin/env swift
import AppKit
import CoreGraphics

func generateIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s))
    image.lockFocus()

    let ctx = NSGraphicsContext.current!.cgContext

    // Background: rounded square with gradient
    let bgRect = CGRect(x: s * 0.06, y: s * 0.06, width: s * 0.88, height: s * 0.88)
    let bgPath = CGPath(roundedRect: bgRect, cornerWidth: s * 0.2, cornerHeight: s * 0.2, transform: nil)

    // Draw shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.02), blur: s * 0.06, color: CGColor(gray: 0, alpha: 0.3))
    ctx.setFillColor(CGColor(gray: 0, alpha: 1))
    ctx.addPath(bgPath)
    ctx.fillPath()
    ctx.restoreGState()

    // Background gradient
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()
    let bgColors = [
        CGColor(red: 0.15, green: 0.15, blue: 0.22, alpha: 1),
        CGColor(red: 0.08, green: 0.08, blue: 0.14, alpha: 1)
    ]
    let bgGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bgGradient, start: CGPoint(x: s/2, y: s * 0.94), end: CGPoint(x: s/2, y: s * 0.06), options: [])
    ctx.restoreGState()

    // Draw color wheel in center
    let wheelCenter = CGPoint(x: s * 0.5, y: s * 0.55)
    let wheelRadius = s * 0.25
    let segments = 64

    for i in 0..<segments {
        let startAngle = CGFloat(i) / CGFloat(segments) * 2 * .pi
        let endAngle = CGFloat(i + 1) / CGFloat(segments) * 2 * .pi
        let hue = CGFloat(i) / CGFloat(segments)

        ctx.saveGState()
        ctx.move(to: wheelCenter)
        ctx.addArc(center: wheelCenter, radius: wheelRadius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        ctx.closePath()

        let color = NSColor(hue: hue, saturation: 0.85, brightness: 0.95, alpha: 1.0).cgColor
        ctx.setFillColor(color)
        ctx.fillPath()
        ctx.restoreGState()
    }

    // White center circle
    let innerRadius = s * 0.1
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: s * 0.02, color: CGColor(gray: 0, alpha: 0.2))
    ctx.setFillColor(CGColor(gray: 1, alpha: 0.95))
    ctx.addEllipse(in: CGRect(x: wheelCenter.x - innerRadius, y: wheelCenter.y - innerRadius,
                               width: innerRadius * 2, height: innerRadius * 2))
    ctx.fillPath()
    ctx.restoreGState()

    // Draw eyedropper
    let dropperCenter = CGPoint(x: s * 0.72, y: s * 0.28)
    let dropperLength = s * 0.28
    let angle: CGFloat = -.pi / 4 // 45 degrees

    // Dropper body
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.01), blur: s * 0.03, color: CGColor(gray: 0, alpha: 0.4))

    let bodyWidth = s * 0.07
    let tipEnd = CGPoint(
        x: dropperCenter.x - cos(angle) * dropperLength * 0.5,
        y: dropperCenter.y - sin(angle) * dropperLength * 0.5
    )
    let bodyEnd = CGPoint(
        x: dropperCenter.x + cos(angle) * dropperLength * 0.5,
        y: dropperCenter.y + sin(angle) * dropperLength * 0.5
    )

    let perpX = -sin(angle) * bodyWidth / 2
    let perpY = cos(angle) * bodyWidth / 2

    // Body rectangle
    ctx.move(to: CGPoint(x: bodyEnd.x + perpX, y: bodyEnd.y + perpY))
    ctx.addLine(to: CGPoint(x: tipEnd.x + perpX * 0.3, y: tipEnd.y + perpY * 0.3))
    ctx.addLine(to: CGPoint(x: tipEnd.x - cos(angle) * s * 0.04, y: tipEnd.y - sin(angle) * s * 0.04))
    ctx.addLine(to: CGPoint(x: tipEnd.x - perpX * 0.3, y: tipEnd.y - perpY * 0.3))
    ctx.addLine(to: CGPoint(x: bodyEnd.x - perpX, y: bodyEnd.y - perpY))
    ctx.closePath()

    ctx.setFillColor(CGColor(gray: 0.9, alpha: 1))
    ctx.fillPath()

    // Dropper grip band
    let gripStart = CGPoint(
        x: dropperCenter.x + cos(angle) * dropperLength * 0.15,
        y: dropperCenter.y + sin(angle) * dropperLength * 0.15
    )
    let gripEnd = CGPoint(
        x: dropperCenter.x + cos(angle) * dropperLength * 0.35,
        y: dropperCenter.y + sin(angle) * dropperLength * 0.35
    )
    ctx.move(to: CGPoint(x: gripStart.x + perpX, y: gripStart.y + perpY))
    ctx.addLine(to: CGPoint(x: gripEnd.x + perpX, y: gripEnd.y + perpY))
    ctx.addLine(to: CGPoint(x: gripEnd.x - perpX, y: gripEnd.y - perpY))
    ctx.addLine(to: CGPoint(x: gripStart.x - perpX, y: gripStart.y - perpY))
    ctx.closePath()
    ctx.setFillColor(CGColor(red: 0.3, green: 0.5, blue: 0.95, alpha: 1))
    ctx.fillPath()

    ctx.restoreGState()

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to path: String, size: Int) {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: size, height: size)

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
    NSGraphicsContext.restoreGraphicsState()

    let data = rep.representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: path))
}

// Generate iconset
let iconsetPath = "ColorPicker.iconset"
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

let sizes: [(name: String, pixels: Int)] = [
    ("icon_16x16", 16),
    ("icon_16x16@2x", 32),
    ("icon_32x32", 32),
    ("icon_32x32@2x", 64),
    ("icon_128x128", 128),
    ("icon_128x128@2x", 256),
    ("icon_256x256", 256),
    ("icon_256x256@2x", 512),
    ("icon_512x512", 512),
    ("icon_512x512@2x", 1024),
]

for entry in sizes {
    let image = generateIcon(size: entry.pixels)
    let path = "\(iconsetPath)/\(entry.name).png"
    savePNG(image, to: path, size: entry.pixels)
    print("Generated \(entry.name).png (\(entry.pixels)x\(entry.pixels))")
}

print("Done! Now run: iconutil -c icns ColorPicker.iconset -o Resources/ColorPicker.icns")

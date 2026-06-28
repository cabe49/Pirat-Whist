import AppKit
import Foundation

struct IconSpec {
    let filename: String
    let pixels: Int
}

let iconSetURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("PiratWhist/Assets.xcassets/AppIcon.appiconset")

try FileManager.default.createDirectory(at: iconSetURL, withIntermediateDirectories: true)

let specs: [IconSpec] = [
    IconSpec(filename: "AppIcon-20x20@1x.png", pixels: 20),
    IconSpec(filename: "AppIcon-20x20@2x.png", pixels: 40),
    IconSpec(filename: "AppIcon-20x20@3x.png", pixels: 60),
    IconSpec(filename: "AppIcon-29x29@1x.png", pixels: 29),
    IconSpec(filename: "AppIcon-29x29@2x.png", pixels: 58),
    IconSpec(filename: "AppIcon-29x29@3x.png", pixels: 87),
    IconSpec(filename: "AppIcon-40x40@1x.png", pixels: 40),
    IconSpec(filename: "AppIcon-40x40@2x.png", pixels: 80),
    IconSpec(filename: "AppIcon-40x40@3x.png", pixels: 120),
    IconSpec(filename: "AppIcon-60x60@2x.png", pixels: 120),
    IconSpec(filename: "AppIcon-60x60@3x.png", pixels: 180),
    IconSpec(filename: "AppIcon-76x76@1x.png", pixels: 76),
    IconSpec(filename: "AppIcon-76x76@2x.png", pixels: 152),
    IconSpec(filename: "AppIcon-83.5x83.5@2x.png", pixels: 167),
    IconSpec(filename: "AppIcon-1024x1024@1x.png", pixels: 1024)
]

func drawDiamond(center: NSPoint, size: CGFloat, color: NSColor) {
    let path = NSBezierPath()
    path.move(to: NSPoint(x: center.x, y: center.y + size))
    path.line(to: NSPoint(x: center.x + size, y: center.y))
    path.line(to: NSPoint(x: center.x, y: center.y - size))
    path.line(to: NSPoint(x: center.x - size, y: center.y))
    path.close()
    color.setFill()
    path.fill()
}

func drawClub(center: NSPoint, radius: CGFloat, color: NSColor) {
    color.setFill()
    NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y, width: radius * 2, height: radius * 2)).fill()
    NSBezierPath(ovalIn: NSRect(x: center.x - radius * 1.65, y: center.y - radius * 0.65, width: radius * 2, height: radius * 2)).fill()
    NSBezierPath(ovalIn: NSRect(x: center.x - radius * 0.35, y: center.y - radius * 0.65, width: radius * 2, height: radius * 2)).fill()

    let stem = NSBezierPath()
    stem.move(to: NSPoint(x: center.x - radius * 0.25, y: center.y - radius * 0.35))
    stem.line(to: NSPoint(x: center.x + radius * 0.25, y: center.y - radius * 0.35))
    stem.line(to: NSPoint(x: center.x + radius * 0.55, y: center.y - radius * 2.1))
    stem.line(to: NSPoint(x: center.x - radius * 0.55, y: center.y - radius * 2.1))
    stem.close()
    stem.fill()
}

func drawCard(center: NSPoint, rotation: CGFloat, label: String, accent: NSColor) {
    NSGraphicsContext.saveGraphicsState()
    let transform = NSAffineTransform()
    transform.translateX(by: center.x, yBy: center.y)
    transform.rotate(byDegrees: rotation)
    transform.translateX(by: -164, yBy: -226)
    transform.concat()

    let cardRect = NSRect(x: 0, y: 0, width: 328, height: 452)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.28)
    shadow.shadowOffset = NSSize(width: 0, height: -18)
    shadow.shadowBlurRadius = 28
    shadow.set()

    let card = NSBezierPath(roundedRect: cardRect, xRadius: 38, yRadius: 38)
    NSColor(calibratedRed: 0.98, green: 0.96, blue: 0.88, alpha: 1).setFill()
    card.fill()
    NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 0)

    NSColor(calibratedWhite: 1, alpha: 0.85).setStroke()
    card.lineWidth = 5
    card.stroke()

    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 112, weight: .heavy),
        .foregroundColor: accent
    ]
    (label as NSString).draw(in: NSRect(x: 38, y: 288, width: 252, height: 128), withAttributes: attrs)
    (label as NSString).draw(in: NSRect(x: 212, y: 36, width: 96, height: 116), withAttributes: attrs)

    if accent == NSColor.black {
        drawClub(center: NSPoint(x: 164, y: 206), radius: 34, color: accent)
    } else {
        drawDiamond(center: NSPoint(x: 164, y: 220), size: 46, color: accent)
    }

    NSGraphicsContext.restoreGraphicsState()
}

func renderIcon(pixels: Int) -> NSImage {
    let image = NSImage(size: NSSize(width: pixels, height: pixels))
    image.lockFocus()
    defer { image.unlockFocus() }

    guard let context = NSGraphicsContext.current?.cgContext else {
        return image
    }

    let scale = CGFloat(pixels) / 1024.0
    context.scaleBy(x: scale, y: scale)

    let rect = NSRect(x: 0, y: 0, width: 1024, height: 1024)
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.02, green: 0.22, blue: 0.15, alpha: 1),
        NSColor(calibratedRed: 0.02, green: 0.42, blue: 0.28, alpha: 1),
        NSColor(calibratedRed: 0.00, green: 0.55, blue: 0.40, alpha: 1)
    ])
    gradient?.draw(in: rect, angle: -35)

    NSColor(calibratedWhite: 1, alpha: 0.045).setFill()
    for x in stride(from: 64, through: 960, by: 128) {
        for y in stride(from: 64, through: 960, by: 128) {
            NSBezierPath(ovalIn: NSRect(x: CGFloat(x) - 5, y: CGFloat(y) - 5, width: 10, height: 10)).fill()
        }
    }

    let ring = NSBezierPath(roundedRect: NSRect(x: 64, y: 64, width: 896, height: 896), xRadius: 190, yRadius: 190)
    NSColor(calibratedWhite: 1, alpha: 0.12).setStroke()
    ring.lineWidth = 18
    ring.stroke()

    drawCard(center: NSPoint(x: 414, y: 518), rotation: -13, label: "P", accent: NSColor.black)
    drawCard(center: NSPoint(x: 604, y: 518), rotation: 13, label: "W", accent: NSColor(calibratedRed: 0.70, green: 0.05, blue: 0.07, alpha: 1))

    let titleShadow = NSShadow()
    titleShadow.shadowColor = NSColor.black.withAlphaComponent(0.45)
    titleShadow.shadowOffset = NSSize(width: 0, height: -8)
    titleShadow.shadowBlurRadius = 14
    titleShadow.set()

    let titleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 128, weight: .heavy),
        .foregroundColor: NSColor(calibratedRed: 1.0, green: 0.84, blue: 0.34, alpha: 1),
        .kern: 8
    ]
    ("PW" as NSString).draw(in: NSRect(x: 330, y: 106, width: 380, height: 148), withAttributes: titleAttrs)
    NSGraphicsContext.current?.cgContext.setShadow(offset: .zero, blur: 0)

    return image
}

func savePNG(_ image: NSImage, to url: URL) throws {
    guard
        let tiffData = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiffData),
        let pngData = bitmap.representation(using: .png, properties: [:])
    else {
        throw CocoaError(.fileWriteUnknown)
    }
    try pngData.write(to: url, options: .atomic)
}

for spec in specs {
    try savePNG(renderIcon(pixels: spec.pixels), to: iconSetURL.appendingPathComponent(spec.filename))
}


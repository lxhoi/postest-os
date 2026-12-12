import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count == 3 else {
    fputs("Usage: generate-icon.swift <source.svg> <output.png>\n", stderr)
    exit(2)
}

let sourceURL = URL(fileURLWithPath: CommandLine.arguments[1])
let outputURL = URL(fileURLWithPath: CommandLine.arguments[2])
let pixelSize = 1024

guard let sourceImage = NSImage(contentsOf: sourceURL) else {
    fputs("Could not decode SVG at \(sourceURL.path)\n", stderr)
    exit(1)
}

guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: pixelSize,
    pixelsHigh: pixelSize,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fputs("Could not allocate icon bitmap\n", stderr)
    exit(1)
}

NSGraphicsContext.saveGraphicsState()
let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.current = graphicsContext
graphicsContext.imageInterpolation = .high
let canvas = CGRect(x: 0, y: 0, width: pixelSize, height: pixelSize)
let iconSize = 824
let inset = (pixelSize - iconSize) / 2
let iconRect = CGRect(x: inset, y: inset, width: iconSize, height: iconSize)
let cornerRadius: CGFloat = 185
graphicsContext.cgContext.clear(canvas)
let iconMask = CGPath(roundedRect: iconRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
graphicsContext.cgContext.saveGState()
graphicsContext.cgContext.setShadow(
    offset: CGSize(width: 0, height: -10),
    blur: 18,
    color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.22)
)
graphicsContext.cgContext.setFillColor(CGColor(red: 0.953, green: 0.941, blue: 0.914, alpha: 1))
graphicsContext.cgContext.addPath(iconMask)
graphicsContext.cgContext.fillPath()
graphicsContext.cgContext.restoreGState()
graphicsContext.cgContext.addPath(iconMask)
graphicsContext.cgContext.clip()
sourceImage.draw(in: iconRect,
                 from: .zero, operation: .sourceOver, fraction: 1)
graphicsContext.flushGraphics()
NSGraphicsContext.restoreGraphicsState()

guard let pngData = bitmap.representation(using: .png, properties: [:]) else {
    fputs("Could not encode PNG icon\n", stderr)
    exit(1)
}
try pngData.write(to: outputURL, options: .atomic)

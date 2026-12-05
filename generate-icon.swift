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
graphicsContext.cgContext.clear(canvas)
let iconMask = CGPath(roundedRect: canvas, cornerWidth: 220, cornerHeight: 220, transform: nil)
graphicsContext.cgContext.addPath(iconMask)
graphicsContext.cgContext.clip()
sourceImage.draw(in: NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize),
                 from: .zero, operation: .copy, fraction: 1)
graphicsContext.flushGraphics()
NSGraphicsContext.restoreGraphicsState()

guard let pngData = bitmap.representation(using: .png, properties: [:]) else {
    fputs("Could not encode PNG icon\n", stderr)
    exit(1)
}
try pngData.write(to: outputURL, options: .atomic)

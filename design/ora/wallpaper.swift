import AppKit

// The two original Ora paths form a small, tone-on-tone impression.
let size = NSSize(width: 5120, height: 3200)
for (name, tone) in [("dawn", 0.963), ("midnight", 0.115)] {
  let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: 5120, pixelsHigh: 3200,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  let graphics = NSGraphicsContext(bitmapImageRep: bitmap)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = graphics
  NSColor(white: tone, alpha: 1).setFill()
  graphics.cgContext.fill(CGRect(origin: .zero, size: size))
  let face = name == "dawn" ? ["#dededc", "#e4e4e2"] : ["#323232", "#2b2b2b"]
  for (i, layer) in ["01-voice", "02-voice"].enumerated() {
    let path = "macos/Ora/Resources/AppIcon.icon/Assets/\(layer).svg"
    let shape = try String(contentsOfFile: path, encoding: .utf8)
      .replacingOccurrences(of: "#[0-9A-Fa-f]{6}", with: face[i], options: .regularExpression)
    let image = NSImage(data: Data(shape.utf8))!
    image.draw(in: CGRect(x: 2200, y: 1240, width: 720, height: 720))
  }
  NSGraphicsContext.restoreGraphicsState()
  let output = URL(fileURLWithPath: "docs/wallpapers/\(name).jpg")
  try bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.97])!.write(to: output)
}

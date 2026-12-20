#!/usr/bin/env swift
import AppKit

let root = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
  .deletingLastPathComponent().deletingLastPathComponent()
let githubOnly = CommandLine.arguments.contains("--github")
let storeOnly = CommandLine.arguments.contains("--store")
func url(_ name: String) -> URL { root.appendingPathComponent(name) }
var cache = [String: CGImage]()
func asset(_ name: String) -> CGImage {
  if let img = cache[name] { return img }
  guard let img = NSBitmapImageRep(data: try! Data(contentsOf: url(name)))?.cgImage else {
    fatalError(name)
  }
  cache[name] = img
  return img
}
let charcoal = NSColor(white: 0.115, alpha: 1)
let paper = NSColor(srgbRed: 0.973, green: 0.971, blue: 0.96, alpha: 1)
let marks = ["01-voice", "02-voice"].map {
  NSImage(contentsOf: url("macos/Ora/Resources/AppIcon.icon/Assets/\($0).svg"))!
}
let posters = "docs/posters/"
let store = "app-store/screenshots/"
let raw = store + "raw/"
let bilingual = CGRect(x: 58, y: 50, width: 1196, height: 292)
let compact = CGRect(x: 58, y: 50, width: 836, height: 220)
struct Page {
  let ctx: CGContext
  let w, h: CGFloat
  let light: Bool
  var ink: NSColor { light ? charcoal : paper }
  var muted: NSColor { NSColor(white: light ? 0.38 : 0.72, alpha: 1) }
  func backdrop() {
    (light ? paper : charcoal).setFill()
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
  }
  func type(
    _ value: String, _ x: CGFloat, _ top: CGFloat, _ size: CGFloat, _ width: CGFloat,
    _ weight: NSFont.Weight = .medium, _ color: NSColor? = nil, center: Bool = false,
    italic: Bool = false
  ) {
    let str = NSAttributedString(
      string: value,
      attributes: [
        .font: italic
          ? NSFont(name: "Baskerville-Italic", size: size)!
          : NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color ?? ink, .kern: italic ? 0 : -size * 0.012,
      ])
    let s = str.size()
    precondition(s.width <= width + 1, "\(value) exceeds width \(s.width) > \(width)")
    str.draw(at: NSPoint(x: center ? (w - s.width) / 2 : x, y: h - top - s.height))
  }
  func mark(_ x: CGFloat, _ top: CGFloat, _ size: CGFloat) {
    for image in marks {
      image.draw(in: CGRect(x: x, y: h - top - size, width: size, height: size))
    }
  }
  func brand() {
    mark(72, 44, 86)
    type("Ora", 154, 64, 37, 120, .semibold)
  }
  func capture(
    _ name: String, _ crop: CGRect, _ x: CGFloat, _ top: CGFloat, _ width: CGFloat,
    _ r: CGFloat = 22
  ) {
    let img = asset(raw + name + ".jpg").cropping(to: crop)!
    let height = width * crop.height / crop.width
    let rect = CGRect(x: x, y: h - top - height, width: width, height: height)
    let path = CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
    ctx.saveGState()
    ctx.setShadow(
      offset: CGSize(width: 0, height: -12), blur: 26,
      color: NSColor.black.withAlphaComponent(0.13).cgColor)
    ctx.addPath(path)
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    ctx.draw(img, in: rect)
    ctx.restoreGState()
  }
}
func render(
  _ name: String, _ w: Int = 1270, _ h: Int = 760, light: Bool = false, _ paint: (Page) -> Void
) {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: w * 2, pixelsHigh: h * 2, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0,
    bitsPerPixel: 0)!
  let graphics = NSGraphicsContext(bitmapImageRep: rep)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = graphics
  let ctx = graphics.cgContext
  ctx.scaleBy(x: 2, y: 2)
  ctx.interpolationQuality = .high
  let page = Page(ctx: ctx, w: CGFloat(w), h: CGFloat(h), light: light)
  page.backdrop()
  paint(page)
  NSGraphicsContext.restoreGraphicsState()
  try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.94])!.write(
    to: url(name + ".jpg"))
}
if !storeOnly {
  render(posters + "github-banner", 1440, 460, light: true) { p in
    p.mark(76, 104, 252)
    p.type("Ora", 334, 146, 128, 280, .semibold)
    p.type("Live translation for Mac", 714, 198, 52, 700, .regular)
  }
  render(posters + "github-captions", 1440, 900, light: true) { p in
    p.type("Bilingual", 100, 80, 38, 550)
    p.capture("bilingual", bilingual, 100, 164, 1240, 34)
    p.type("Compact", 100, 555, 38, 400)
    p.capture("compact", compact, 100, 636, 730, 22)
  }
}
if !githubOnly && !storeOnly {
  render(posters + "caption", 1196, 292) { p in
    p.ctx.draw(
      asset(raw + "bilingual.jpg").cropping(to: bilingual)!,
      in: CGRect(x: 0, y: 0, width: p.w, height: p.h))
  }
  for light in [true, false] {
    render(posters + (light ? "hero-light" : "hero-dark"), light: light) { p in
      p.brand()
      p.type("See you tomorrow.", 94, 226, 100, 1110, .regular)
      p.type("À demain.", 96, 340, 112, 1110, .regular, p.muted, italic: true)
      p.type("Live translation for Mac", 98, 630, 30, 1000, .regular)
    }
  }
  render(posters + "square", 1080, 1080, light: true) { p in
    p.mark(180, 180, 720)
  }
  for f in [
    ("local", "On your Mac.", "Speech recognition and translation run locally by default."),
    ("offline", "Translate offline.", "Download the models before you go."),
    (
      "private", "Your speech stays local.",
      "Ora asks before each session with an external service."
    ),
    (
      "free", "Free on Mac.",
      "Local mode needs no account. Requires Apple silicon and macOS 15 or later."
    ),
  ] {
    render(posters + f.0, light: true) { p in
      p.brand()
      p.type(f.1, 94, 300, 86, 1110, .regular)
      p.type(f.2, 98, 452, 29, 1110, .regular, p.muted)
    }
  }
  render(posters + "instant", light: true) { p in
    p.type("Live bilingual captions", 0, 124, 68, 1170, .medium, nil, center: true)
    p.capture("bilingual", bilingual, 105, 314, 1060, 30)
  }
  render(posters + "accurate", light: true) { p in
    p.type("Just the translation", 0, 144, 68, 1170, .medium, nil, center: true)
    p.capture("compact", compact, 225, 326, 820, 23)
  }
  render(posters + "languages", light: true) { p in
    p.brand()
    for (i, line) in ["See you tomorrow.", "À demain.", "また明日。", "明天见。"].enumerated() {
      p.type(line, 96, 194 + CGFloat(i) * 112, 72, 1080, .regular, i == 0 ? p.ink : p.muted)
    }
  }
  render(posters + "say-it", light: true) { p in
    p.brand()
    p.type("One conversation.", 96, 242, 98, 1090, .regular)
    p.type("Two languages.", 96, 360, 112, 1090, .regular, p.muted, italic: true)
  }
}
if !githubOnly {
  let copy = [
    "en-US": [
      "Live translation for Mac", "Two languages. One window.",
      "Follow meetings and videos with live bilingual captions.",
      "Audio and captions", "Your mic, your Mac", "or both.", "Capture both sides of a call.",
      "Switch to compact view to save space.",
      "On-device mode", "Download once.", "Translate offline.",
      "By default, speech stays on your Mac.",
    ],
    "zh-Hans": [
      "Mac 实时翻译", "听原声，看双语字幕", "开会、听课、看视频，原文和译文一起看。",
      "音频与字幕", "听哪一路声音，", "由你选择", "开会时同时翻译双方的声音。", "切到紧凑模式，只看译文。",
      "本机模式", "下载好模型，", "离线也能翻译", "默认在 Mac 上识别和翻译语音。",
    ],
    "ja": [
      "Mac のリアルタイム翻訳", "原文と訳文を、ひと目で。", "会議も動画も、話し手の声に合わせて2言語の字幕を表示。",
      "音声と字幕", "マイクの声も、", "Mac の音も。", "通話では双方の声を翻訳できます。", "コンパクト表示なら、字幕は訳文だけ。",
      "デバイス上で処理", "モデルを保存して、", "オフラインで翻訳。", "標準設定では、音声は Mac の中で処理されます。",
    ],
    "es-ES": [
      "Traducción en directo para Mac", "Dos idiomas en una ventana.",
      "Sigue reuniones y vídeos con subtítulos bilingües en directo.",
      "Audio y subtítulos", "El micrófono, el Mac", "o ambos.",
      "Traduce ambos lados de la conversación.", "Ahorra espacio con la vista compacta.",
      "Modo local", "Descarga los modelos.", "Traduce sin internet.",
      "Por defecto, el audio se procesa en tu Mac.",
    ],
  ]
  let locales = ["en-US", "zh-Hans", "ja", "es-ES"]
  for lang in locales {
    let c = copy[lang]!
    let prefix = store + lang + "/"
    try! FileManager.default.createDirectory(at: url(prefix), withIntermediateDirectories: true)
    render(prefix + "01", 1440, 900, light: true) { p in
      p.type(c[1], 0, 154, 76, 1300, .medium, nil, center: true)
      p.type(c[2], 0, 276, 34, 1300, .regular, p.muted, center: true)
      p.capture("bilingual", bilingual, 118, 436, 1204, 34)
    }
    render(prefix + "02", 1440, 900, light: true) { p in
      p.type(c[4], 92, 180, 60, 668)
      p.type(c[5], 92, 256, 60, 668)
      p.type(c[6], 94, 378, 30, 660, .regular, p.muted)
      p.type(c[7], 94, 426, 30, 660, .regular, p.muted)
      p.capture("compact", compact, 94, 554, 590, 18)
      p.capture("general", CGRect(x: 0, y: 0, width: 1200, height: 1344), 788, 136, 560, 36)
    }
    render(prefix + "03", 1440, 900, light: true) { p in
      let joiner = (lang == "ja" || lang == "zh-Hans") ? "" : " "
      p.type(c[9] + joiner + c[10], 0, 128, 59, 1330, .medium, nil, center: true)
      p.type(c[11], 0, 230, 34, 1300, .regular, p.muted, center: true)
      p.capture("privacy", CGRect(x: 0, y: 0, width: 1200, height: 506), 240, 368, 960, 52)
    }
  }
  render(store + "overview", 1440, 1200, light: true) { p in
    NSColor(white: 0.84, alpha: 1).setFill()
    p.ctx.fill(CGRect(x: 0, y: 0, width: p.w, height: p.h))
    for (row, lang) in locales.enumerated() {
      for n in 1...3 {
        let img = asset(store + lang + "/0" + String(n) + ".jpg")
        p.ctx.draw(
          img,
          in: CGRect(
            x: CGFloat(n - 1) * 480 + 8, y: CGFloat(3 - row) * 300 + 5, width: 464, height: 290))
      }
    }
  }
}

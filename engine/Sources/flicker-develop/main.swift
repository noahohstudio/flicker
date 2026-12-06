import Foundation
import CoreImage
import FlickerDevelop

// flicker-develop: develop photos into every Flicker stock and lay them out side by side.
//
//   swift run -c release flicker-develop [--out DIR] [--size PX] [--stocks day,mono,digi] [--seed N] FILE...
//   swift run -c release flicker-develop --stages [--names portrait,outdoor] [--out DIR] [--size PX] FILE...
//   swift run -c release flicker-develop --film-exposure -2,-1,0,1,2 [--scene-ev 8,6,5,4,3] [--names a] FILE...
//   swift run -c release flicker-develop --selftest
//
// The exposure model (see FilmExposure.swift) is on by default for any file with EXIF: the capture bias is undone,
// and dim light and the film exposure chosen at capture show as film would show them. The chosen exposure comes
// from a frames.json next to the file (Flicker Lab's own), or else the EXIF bias. --no-exposure-model turns it off.
// --film-exposure and --scene-ev develop each file once per value into a strip (NAME__STOCK__film-exposure.jpg,
// NAME__STOCK__low-light.jpg): the first replaces the chosen exposure, the second pretends the scene was that dim.
//
// --stages develops each file in each stock one influence at a time (see `Influences.stages`) and
// writes every cumulative stage as NAME__STOCK__NN-SLUG.jpg (1400 px long edge unless --size), plus
// NAME__STOCK__strip.jpg with all stages side by side. --names gives each file a short name, in order.
//
// DNG files take the RAW path (scene-linear, Apple's processing off). JPEG/HEIC take the
// processed path (Apple's photo, partly un-tone-mapped), which is also the in-app fallback.

let developer = Developer()
var args = Array(CommandLine.arguments.dropFirst())

enum Tuning {
    static func json(_ stock: Stock) -> String {
        let e = JSONEncoder()
        e.outputFormatting = .sortedKeys
        return (try? e.encode(stock)).map { String(decoding: $0, as: UTF8.self) } ?? ""
    }
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

// MARK: Self test

func selfTest() {
    func constant(_ v: Double) -> CIImage {
        CIImage(color: CIColor(red: v, green: v, blue: v, alpha: 1, colorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!)!)
            .cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8))
    }
    let sum = developer.pixel(constant(0.2).applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: constant(0.3)]))
    print("addition 0.2 + 0.3      ->", sum.map { String(format: "%.3f", $0) }.joined(separator: " "), "(want 0.5 0.5 0.5 1)")
    let ll = developer.pixel(constant(0.6).applyingFilter("CILinearLightBlendMode", parameters: [kCIInputBackgroundImageKey: constant(0.4)]))
    print("linear light 0.4 / 0.6  ->", ll.map { String(format: "%.3f", $0) }.joined(separator: " "), "(want 0.6 0.6 0.6 1)")
    let big = developer.pixel(constant(1.5).applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: constant(0.5)]))
    print("addition above 1        ->", big.map { String(format: "%.3f", $0) }.joined(separator: " "), "(want 2.0, unclamped)")

    // Measure the softened noise's standard deviation at a few clump sizes
    for px in [1.0, 1.5, 2.5] {
        let n = CIFilter(name: "CIRandomGenerator")!.outputImage!
            .transformed(by: CGAffineTransform(scaleX: px, y: px))
            .applyingGaussianBlur(sigma: px * 0.45)
        let side = 256
        var buf = [Float](repeating: 0, count: side * side * 4)
        developer.context.render(n, toBitmap: &buf, rowBytes: side * 16, bounds: CGRect(x: 100, y: 100, width: side, height: side),
                                 format: .RGBAf, colorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!)
        var values = [Double]()
        for i in stride(from: 0, to: buf.count, by: 4) { values.append(Double(buf[i])) }
        let mean = values.reduce(0, +) / Double(values.count)
        let sd = sqrt(values.map { ($0 - mean) * ($0 - mean) }.reduce(0, +) / Double(values.count))
        print(String(format: "noise at %.1f px          -> mean %.3f, sd %.3f", px, mean, sd))
    }

    // Grain must leave the average brightness alone: mid grey with and without grain, in display levels (0-255)
    func meanLevel(_ img: CIImage) -> Double {
        let r = CGRect(x: 0, y: 0, width: 1024, height: 768)
        var buf = [Float](repeating: 0, count: Int(r.width * r.height) * 4)
        developer.context.render(img, toBitmap: &buf, rowBytes: Int(r.width) * 16, bounds: r, format: .RGBAf,
                                 colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
        var total = 0.0
        for i in stride(from: 0, to: buf.count, by: 4) { total += Double(buf[i] + buf[i + 1] + buf[i + 2]) / 3 }
        return total / Double(buf.count / 4) * 255
    }
    let flat = CIImage(color: CIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1, colorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!)!)
        .cropped(to: CGRect(x: 0, y: 0, width: 1024, height: 768))

    // Grain must look the same at any size: developed small, it should match the full frame scaled down.
    // Measures the grain's spread (in display levels) on flat grey at full width and at 1600 and 360 px.
    func spread(_ img: CIImage) -> Double {
        let e = img.extent
        let r = CGRect(x: e.midX - 128, y: e.midY - 128, width: 256, height: 256).integral
        var buf = [Float](repeating: 0, count: Int(r.width * r.height) * 4)
        developer.context.render(img, toBitmap: &buf, rowBytes: Int(r.width) * 16, bounds: r, format: .RGBAf,
                                 colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
        var v = [Double]()
        for i in stride(from: 0, to: buf.count, by: 4) { v.append(Double(buf[i + 1]) * 255) }
        let m = v.reduce(0, +) / Double(v.count)
        return sqrt(v.map { ($0 - m) * ($0 - m) }.reduce(0, +) / Double(v.count))
    }
    let grey = CIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1, colorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!)!
    for stock in Stock.all {
        var line = "grain size \(stock.name.padding(toLength: 5, withPad: " ", startingAt: 0))"
        let full = developer.develop(CIImage(color: grey).cropped(to: CGRect(x: 0, y: 0, width: 4032, height: 3024)), kind: .processed,
                                     stock: stock, seed: 7, influences: Influences.film.union(.grain))
        for width in [1600.0, 360.0] {
            let small = developer.develop(CIImage(color: grey).cropped(to: CGRect(x: 0, y: 0, width: width, height: width * 0.75)), kind: .processed,
                                          stock: stock, seed: 7, influences: Influences.film.union(.grain))
            let s = width / 4032
            let scaled = full.applyingFilter("CILanczosScaleTransform", parameters: [kCIInputScaleKey: s, kCIInputAspectRatioKey: 1.0])
            line += String(format: " | %.0f px: %.2f developed small, %.2f full frame scaled down", width, spread(small), spread(scaled))
        }
        print(line + String(format: " | full %.2f levels", spread(full)))
    }
    for stock in Stock.all {
        let without = meanLevel(developer.develop(flat, kind: .processed, stock: stock, seed: 7, influences: .film))
        let with = meanLevel(developer.develop(flat, kind: .processed, stock: stock, seed: 7, influences: Influences.film.union(.grain)))
        print(String(format: "grain shift %@ -> %+.1f levels (want about 0)", stock.name.padding(toLength: 5, withPad: " ", startingAt: 0), with - without))
    }

    // The exposure model: no exposure at all leaves a stock exactly as it is; then each stock in falling light
    for stock in Stock.all {
        let same = Tuning.json(stock.exposed(FilmExposure(captureBias: 0, chosen: 0, sceneEV100: nil))) == Tuning.json(stock)
        print("exposure \(stock.name.padding(toLength: 5, withPad: " ", startingAt: 0)) neutral -> \(same ? "unchanged" : "CHANGED (want unchanged)")")
    }
    for stock in Stock.all {
        let r = ExposureResponse.of(stock)
        var line = String(format: "exposure %@ min EV %.1f |", stock.name.padding(toLength: 5, withPad: " ", startingAt: 0), r.minSceneEV100)
        for ev in [9.0, 6.5, 5.9, 5.0, 4.0, 2.0] {
            let rep = stock.exposureReport(FilmExposure(captureBias: 0, chosen: 0, sceneEV100: ev))
            line += String(format: " EV %.1f: %.2f under, shows %+.2f, grain ×%.2f |", ev, rep.lowLight, rep.shown, rep.grain)
        }
        print(line)
        let over = stock.exposureReport(FilmExposure(captureBias: 0, chosen: 2, sceneEV100: 9))
        let under = stock.exposureReport(FilmExposure(captureBias: 0, chosen: -2, sceneEV100: 2))
        print(String(format: "exposure %@ +2 in daylight shows %+.2f, grain ×%.2f | −2 in the dark: %.2f total, shows %+.2f, grain ×%.2f",
                     stock.name.padding(toLength: 5, withPad: " ", startingAt: 0), over.shown, over.grain, under.total, under.shown, under.grain))
        // The capture bias is undone in full: shot at −⅓, exposure goes up by ⅓
        let undone = stock.exposed(FilmExposure(captureBias: -1.0 / 3, chosen: 0, sceneEV100: 9)).exposure - stock.exposure
        print(String(format: "exposure %@ capture bias −⅓ -> exposure %+.3f (want +0.333)", stock.name.padding(toLength: 5, withPad: " ", startingAt: 0), undone))
    }

    // Tone curve sanity: mid grey and white through each stock (processed path)
    for stock in Stock.all {
        let model = FilmModel(stock: stock, input: .processed)
        let grey = model.evaluate([0.18, 0.18, 0.18]).map { String(format: "%.3f", $0) }.joined(separator: " ")
        let white = model.evaluate([0.95, 0.95, 0.95]).map { String(format: "%.3f", $0) }.joined(separator: " ")
        let black = model.evaluate([0.0, 0.0, 0.0]).map { String(format: "%.3f", $0) }.joined(separator: " ")
        print("\(stock.name.padding(toLength: 5, withPad: " ", startingAt: 0)) black \(black) | grey \(grey) | white \(white)")
    }
}

if args.first == "--print-stocks" {
    // The engine's stocks as JSON: a starting point for candidate files (--stock-file).
    let e = JSONEncoder()
    e.outputFormatting = [.prettyPrinted, .sortedKeys]
    print(String(decoding: try! e.encode(Stock.all), as: UTF8.self))
    exit(0)
}

if args.first == "--selftest" {
    selfTest()
    exit(0)
}

// MARK: Arguments

var outDir = URL(fileURLWithPath: "developed", isDirectory: true)
var longEdge: CGFloat?
var stocks = Stock.all
var inputs: [URL] = []
var stagesMode = false
var names: [String] = []
var fixedSeed: UInt64?
var exposureModel = true
var filmExposures: [Double] = []
var sceneEVs: [Double] = []
func numbers(_ text: String) -> [Double] {
    text.split(separator: ",").compactMap { Double($0.replacingOccurrences(of: "−", with: "-")) }
}
var i = 0
while i < args.count {
    switch args[i] {
    case "--out": i += 1; outDir = URL(fileURLWithPath: args[i], isDirectory: true)
    case "--size": i += 1; longEdge = CGFloat(Double(args[i]) ?? 2400)
    case "--stocks":
        i += 1
        let ids = args[i].split(separator: ",").map(String.init)
        stocks = Stock.all.filter { ids.contains($0.id) }
    case "--stages": stagesMode = true
    case "--names": i += 1; names = args[i].split(separator: ",").map(String.init)
    case "--seed": i += 1; fixedSeed = UInt64(args[i])
    case "--no-exposure-model": exposureModel = false
    case "--clip-raw": developer.keepsRawHighlights = false   // the decode before Dec 2, for comparing
    case "--film-exposure": i += 1; filmExposures = numbers(args[i])
    case "--scene-ev": i += 1; sceneEVs = numbers(args[i])
    case "--stock-file":
        // Candidate stocks, kept as they are (their own id and name): one stock, a list, or {key: stock}.
        i += 1
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: args[i])) else { fail("can't read \(args[i])") }
        let list = (try? JSONDecoder().decode([Stock].self, from: data))
            ?? (try? JSONDecoder().decode([String: Stock].self, from: data)).map { $0.values.sorted { $0.id < $1.id } }
            ?? (try? JSONDecoder().decode(Stock.self, from: data)).map { [$0] }
        guard let list else { fail("\(args[i]) isn't a stock, a list of stocks or a dictionary of stocks") }
        if !args.contains("--stocks") && stocks.map(\.id) == Stock.all.map(\.id) { stocks = [] }
        stocks += list
    case "--tuned":
        // Stocks tuned on the phone: Flicker Lab's "Copy settings" JSON (one stock) or its saved
        // tunedStocks dictionary ({id: stock}). Each develops beside the engine's own, as "<id>-tuned".
        i += 1
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: args[i])) else { fail("can't read \(args[i])") }
        let decoded = (try? JSONDecoder().decode([String: Stock].self, from: data)).map { Array($0.values) }
            ?? (try? JSONDecoder().decode(Stock.self, from: data)).map { [$0] }
        guard let tuned = decoded else { fail("\(args[i]) isn't a stock or a dictionary of stocks") }
        for var t in tuned.sorted(by: { $0.id < $1.id }) {
            t.id += "-tuned"
            t.name += " · tuned"
            stocks.append(t)
        }
    default: inputs.append(URL(fileURLWithPath: args[i]))
    }
    i += 1
}
if inputs.isEmpty {
    fail("usage: flicker-develop [--out DIR] [--size PX] [--stocks day,mono,digi] [--seed N] FILE...\n" +
         "       flicker-develop --stages [--names a,b] [--out DIR] [--size PX] [--stocks ...] FILE...")
}
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

// MARK: Exposure

/// The film exposure a file was shot at: its EXIF, and the exposure chosen at capture from a frames.json beside it
/// (Flicker Lab's: `filmExposure`, or for older frames `exposureBias`), or else the EXIF bias.
func filmExposure(for url: URL) -> FilmExposure? {
    guard let capture = CaptureInfo.read(url) else { return nil }
    var chosen = capture.bias
    var captureBias: Double?
    let index = url.deletingLastPathComponent().appendingPathComponent("frames.json")
    if let data = try? Data(contentsOf: index),
       let list = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
       let frame = list.first(where: { ($0["rawFile"] as? String) == url.lastPathComponent || ($0["processedFile"] as? String) == url.lastPathComponent }) {
        let bias = (frame["exposureBias"] as? NSNumber)?.doubleValue
        captureBias = bias
        chosen = (frame["filmExposure"] as? NSNumber)?.doubleValue ?? bias ?? chosen
    }
    return FilmExposure(capture: capture, chosen: chosen, captureBias: captureBias)
}

/// The stock as this file develops: with the exposure model, or as it is.
func developing(_ stock: Stock, _ exposure: FilmExposure?) -> Stock {
    guard exposureModel, let exposure else { return stock }
    return stock.exposed(exposure)
}

func ev(_ v: Double) -> String {
    let thirds = Int((v * 3).rounded())
    if thirds == 0 { return "0" }
    let whole = abs(thirds) / 3, rest = abs(thirds) % 3
    let frac = rest == 0 ? "" : (rest == 1 ? "⅓" : "⅔")
    return (thirds < 0 ? "−" : "+") + (whole == 0 ? "" : "\(whole)") + frac
}

// MARK: Contact sheet

func label(_ text: String, height: CGFloat) -> CIImage {
    let f = CIFilter(name: "CITextImageGenerator")!
    f.setValue(text, forKey: "inputText")
    f.setValue("HelveticaNeue", forKey: "inputFontName")
    f.setValue(height * 0.42, forKey: "inputFontSize")
    f.setValue(1.0, forKey: "inputScaleFactor")
    return f.outputImage ?? CIImage.empty()
}

func sheet(_ tiles: [(String, CIImage)], tileWidth: CGFloat = 1000) -> CIImage {
    let cols = 2
    let rows = Int(ceil(Double(tiles.count) / Double(cols)))
    let first = tiles[0].1.extent
    let tileHeight = tileWidth * first.height / first.width
    let labelH: CGFloat = 56, gap: CGFloat = 28, margin: CGFloat = 48
    let width = margin * 2 + CGFloat(cols) * tileWidth + CGFloat(cols - 1) * gap
    let height = margin * 2 + CGFloat(rows) * (tileHeight + labelH) + CGFloat(rows - 1) * gap
    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    var out = CIImage(color: CIColor(red: 0.96, green: 0.96, blue: 0.95)).cropped(to: canvas)
    for (index, (name, image)) in tiles.enumerated() {
        let col = index % cols, row = index / cols
        let e = image.extent
        let s = tileWidth / e.width
        let x = margin + CGFloat(col) * (tileWidth + gap)
        let top = height - margin - CGFloat(row) * (tileHeight + labelH + gap)
        let placed = image.transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY).concatenating(CGAffineTransform(scaleX: s, y: s)))
            .transformed(by: CGAffineTransform(translationX: x, y: top - tileHeight))
        out = placed.composited(over: out)
        let text = label(name, height: labelH)
        out = text.transformed(by: CGAffineTransform(translationX: x - text.extent.minX, y: top - tileHeight - labelH + 12 - text.extent.minY)).composited(over: out)
    }
    return out.cropped(to: canvas)
}

// MARK: Stages

/// White text on a transparent background, for the dark strip.
func lightLabel(_ text: String, size: CGFloat, ink: CGFloat) -> CIImage {
    let f = CIFilter(name: "CITextImageGenerator")!
    f.setValue(text, forKey: "inputText")
    f.setValue("HelveticaNeue-Light", forKey: "inputFontName")
    f.setValue(size, forKey: "inputFontSize")
    f.setValue(1.0, forKey: "inputScaleFactor")
    guard let t = f.outputImage else { return CIImage.empty() }
    return t.applyingFilter("CIColorMatrix", parameters: [
        "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0),
        "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
        "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0),
        "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
        "inputBiasVector": CIVector(x: ink, y: ink, z: ink, w: 0),
    ])
}

/// Every stage side by side on one dark row, each labelled underneath.
func strip(_ tiles: [(String, CIImage)], title: String, tileHeight: CGFloat = 440) -> CIImage {
    let first = tiles[0].1.extent
    let tileWidth = (tileHeight * first.width / first.height).rounded()
    let margin: CGFloat = 40, gap: CGFloat = 12, titleH: CGFloat = 64, labelH: CGFloat = 44
    let width = margin * 2 + CGFloat(tiles.count) * tileWidth + CGFloat(tiles.count - 1) * gap
    let height = margin + titleH + tileHeight + labelH + margin * 0.5
    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    let paper = 29.0 / 255.0
    var out = CIImage(color: CIColor(red: paper, green: paper, blue: paper)).cropped(to: canvas)
    let head = lightLabel(title, size: 26, ink: 0.96)
    out = head.transformed(by: CGAffineTransform(translationX: margin - head.extent.minX, y: height - margin - 30 - head.extent.minY)).composited(over: out)
    let top = height - margin - titleH
    for (index, (name, image)) in tiles.enumerated() {
        let e = image.extent
        let s = tileHeight / e.height
        let x = margin + CGFloat(index) * (tileWidth + gap)
        let placed = image.transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY).concatenating(CGAffineTransform(scaleX: s, y: s)))
            .transformed(by: CGAffineTransform(translationX: x, y: top - tileHeight))
        out = placed.composited(over: out)
        let text = lightLabel(name, size: 17, ink: index == 0 ? 0.63 : 0.96)
        out = text.transformed(by: CGAffineTransform(translationX: x - text.extent.minX, y: top - tileHeight - 30 - text.extent.minY)).composited(over: out)
    }
    return out.cropped(to: canvas)
}

/// A seed that stays the same from run to run (Swift's hashValue doesn't), so stage images are reproducible.
func stableSeed(_ text: String) -> UInt64 {
    var h: UInt64 = 0xcbf29ce484222325
    for b in text.utf8 { h = (h ^ UInt64(b)) &* 0x100000001b3 }
    return h & 0x7fffffff
}

if stagesMode {
    let size = longEdge ?? 1400
    for (index, url) in inputs.enumerated() {
        let name = index < names.count ? names[index] : url.deletingPathExtension().lastPathComponent
        let seed = fixedSeed ?? stableSeed(name)
        let exposure = filmExposure(for: url)
        for stock in stocks.map({ developing($0, exposure) }) {
            let started = Date()
            // RAW loads differently with and without the film's white balance; a processed photo doesn't.
            guard let withBalance = developer.load(url, stock: stock, longEdge: size, influences: .all),
                  let without = developer.load(url, stock: stock, longEdge: size, influences: []) else { fail("Couldn't read \(url.path)") }
            var tiles: [(String, CIImage)] = []
            for k in 0...Influences.stages.count {
                let influences = Influences.cumulative(k)
                let (image, kind) = influences.contains(.balance) ? withBalance : without
                let developed = developer.develop(image, kind: kind, stock: stock, seed: seed, influences: influences)
                let slug = k == 0 ? "source" : Influences.stages[k - 1].slug
                let file = outDir.appendingPathComponent("\(name)__\(stock.id)__\(String(format: "%02d", k))-\(slug).jpg")
                do { try developer.writeJPEG(developed, to: file, quality: 0.9) } catch { fail("Couldn't write \(file.path): \(error)") }
                let label = k == 0 ? (kind == .raw ? "RAW, no film" : "Apple's photo") : "+ " + Influences.stages[k - 1].title.lowercased()
                tiles.append((label, developed))
            }
            let kind = withBalance.kind.rawValue
            let stripFile = outDir.appendingPathComponent("\(name)__\(stock.id)__strip.jpg")
            do { try developer.writeJPEG(strip(tiles, title: "\(name) · \(stock.name) v\(stock.version) · \(kind)"), to: stripFile, quality: 0.88) }
            catch { fail("Couldn't write strip: \(error)") }
            print(String(format: "stages %@ -> %@ (%.1fs)", name, stock.name, Date().timeIntervalSince(started)))
        }
    }
    exit(0)
}

// MARK: Exposure strips

if !filmExposures.isEmpty || !sceneEVs.isEmpty {
    let size = longEdge ?? 1400
    for (index, url) in inputs.enumerated() {
        let name = index < names.count ? names[index] : url.deletingPathExtension().lastPathComponent
        let seed = fixedSeed ?? stableSeed(name)
        guard let shot = filmExposure(for: url) else { fail("\(url.path) has no EXIF, so there's no exposure to model") }
        for stock in stocks {
            guard let (image, kind) = developer.load(url, stock: stock, longEdge: size) else { fail("Couldn't read \(url.path)") }
            let r = ExposureResponse.of(stock)
            func run(_ slug: String, _ title: String, _ cases: [(String, FilmExposure)]) {
                var tiles: [(String, CIImage)] = []
                for (k, (label, e)) in cases.enumerated() {
                    let developed = developer.develop(image, kind: kind, stock: stock.exposed(e), seed: seed)
                    let file = outDir.appendingPathComponent("\(name)__\(stock.id)__\(slug)-\(k).jpg")
                    do { try developer.writeJPEG(developed, to: file, quality: 0.9) } catch { fail("Couldn't write \(file.path): \(error)") }
                    let rep = stock.exposureReport(e)
                    let shows = abs(rep.shown) < 0.005 ? "0" : String(format: "%+.2f", rep.shown).replacingOccurrences(of: "-", with: "−")
                    tiles.append((label + String(format: " · shows %@ EV · grain ×%.2f", shows, rep.grain), developed))
                }
                let stripFile = outDir.appendingPathComponent("\(name)__\(stock.id)__\(slug).jpg")
                do { try developer.writeJPEG(strip(tiles, title: title), to: stripFile, quality: 0.88) } catch { fail("Couldn't write strip: \(error)") }
                print("\(slug) \(name) -> \(stock.name)")
            }
            if !filmExposures.isEmpty {
                run("film-exposure", String(format: "%@ · %@ · film exposure, scene EV %.1f", name, stock.name, shot.sceneEV100 ?? .nan),
                    filmExposures.map { v in ("\(ev(v)) EV", FilmExposure(captureBias: shot.captureBias, chosen: v, sceneEV100: shot.sceneEV100)) })
            }
            if !sceneEVs.isEmpty {
                run("low-light", String(format: "%@ · %@ · the same frame in dimmer light (the film camera's limit is EV %.1f)", name, stock.name, r.minSceneEV100),
                    sceneEVs.map { v in
                        let e = FilmExposure(captureBias: shot.captureBias, chosen: 0, sceneEV100: v)
                        let under = e.lowLight(r)
                        return (String(format: "scene EV %.1f", v) + (under > 0 ? String(format: ", %.2g under", under) : ""), e)
                    })
            }
        }
    }
    exit(0)
}

// MARK: Develop

for url in inputs {
    let longEdge = longEdge ?? 2400
    let base = url.deletingPathExtension().lastPathComponent
    let seed = fixedSeed ?? UInt64(truncatingIfNeeded: base.hashValue & 0x7fffffff)
    guard let reference = developer.loadReference(url, longEdge: longEdge) else { fail("Couldn't read \(url.path)") }
    var tiles: [(String, CIImage)] = [("iPhone", reference)]
    let started = Date()
    let exposure = filmExposure(for: url)
    if exposureModel, let e = exposure {
        print(String(format: "%@: scene EV %.1f, shot at %@, film exposure %@", base, e.sceneEV100 ?? .nan, ev(e.captureBias), ev(e.chosen)))
    }
    for stock in stocks.map({ developing($0, exposure) }) {
        guard let (image, kind) = developer.load(url, stock: stock, longEdge: longEdge) else { fail("Couldn't read \(url.path)") }
        let developed = developer.develop(image, kind: kind, stock: stock, seed: seed)
        let file = outDir.appendingPathComponent("\(base)__\(stock.id).jpg")
        do { try developer.writeJPEG(developed, to: file) } catch { fail("Couldn't write \(file.path): \(error)") }
        tiles.append(("\(stock.name) · v\(stock.version) · \(kind.rawValue)", developed))
        print("developed \(base) -> \(stock.name) (\(kind.rawValue))")
    }
    let sheetFile = outDir.appendingPathComponent("\(base)__sheet.jpg")
    do { try developer.writeJPEG(sheet(tiles), to: sheetFile, quality: 0.88) } catch { fail("Couldn't write sheet: \(error)") }
    print(String(format: "sheet -> %@ (%.1fs)", sheetFile.path, Date().timeIntervalSince(started)))
}

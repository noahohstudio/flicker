import Foundation
import CoreImage

/// Develops frames: RAW or processed in, finished film photo out.
/// Order matters and mirrors the real process: light spills in the emulsion (halation, glow),
/// the film and print respond (the LUT), the print is soft or crisp, grain sits in the print.
public final class Developer {
    public let context: CIContext
    private var cubes: [String: Data] = [:]
    static let linear = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!
    static let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
    public static let cubeDimension = 64
    /// Keep the RAW's highlights above white. Off, Core Image clips the decode at 1.0 and lights, windows and
    /// bright walls all flatten to one grey (that was the case until Dec 2). On, they keep up to about
    /// 2.3 stops above white, so the film shoulder has real detail to roll off and light can spill.
    public var keepsRawHighlights = true

    public init() {
        context = CIContext(options: [.workingColorSpace: Developer.linear, .cacheIntermediates: false])
    }

    // MARK: Loading

    /// Loads a frame. RAW (DNG) is decoded to scene-linear with Apple's global curve, local tone
    /// mapping and sharpening switched off, and the white balance pulled toward the film's own.
    public func load(_ url: URL, stock: Stock, longEdge: CGFloat?) -> (image: CIImage, kind: InputKind)? {
        load(url, stock: stock, longEdge: longEdge, influences: .all)
    }

    /// As `load(_:stock:longEdge:)`. Without `.balance`, a RAW frame keeps the iPhone's own white
    /// balance instead of being pulled toward the film's.
    public func load(_ url: URL, stock: Stock, longEdge: CGFloat?, influences: Influences) -> (image: CIImage, kind: InputKind)? {
        if url.pathExtension.lowercased() == "dng" {
            guard let raw = CIRAWFilter(imageURL: url) else { return nil }
            raw.boostAmount = 0
            if raw.isLocalToneMapSupported { raw.localToneMapAmount = 0 }
            raw.sharpnessAmount = 0
            // 2 is the most extended range the decoder gives: highlights up to 5× white (Dec 2, measured).
            raw.extendedDynamicRangeAmount = keepsRawHighlights ? 2 : 0
            if influences.contains(.balance) {
                let asShot = Double(raw.neutralTemperature)
                raw.neutralTemperature = Float(asShot + (stock.nativeKelvin - asShot) * (1 - stock.rawAdaptation))
            }
            if let s = longEdge {
                let native = max(raw.nativeSize.width, raw.nativeSize.height)
                if native > s { raw.scaleFactor = Float(s / native) }
            }
            guard let image = raw.outputImage else { return nil }
            return (image, .raw)
        }
        guard var image = CIImage(contentsOf: url, options: [.applyOrientationProperty: true]) else { return nil }
        if let s = longEdge { image = Self.fit(image, longEdge: s) }
        return (image, .processed)
    }

    /// The baseline to compare against: Apple's own rendering of the same frame.
    public func loadReference(_ url: URL, longEdge: CGFloat?) -> CIImage? {
        if url.pathExtension.lowercased() == "dng" {
            guard let raw = CIRAWFilter(imageURL: url) else { return nil }
            if let s = longEdge {
                let native = max(raw.nativeSize.width, raw.nativeSize.height)
                if native > s { raw.scaleFactor = Float(s / native) }
            }
            return raw.outputImage
        }
        guard let image = CIImage(contentsOf: url, options: [.applyOrientationProperty: true]) else { return nil }
        return longEdge.map { Self.fit(image, longEdge: $0) } ?? image
    }

    static func fit(_ image: CIImage, longEdge: CGFloat) -> CIImage {
        let e = image.extent
        let s = longEdge / max(e.width, e.height)
        guard s < 1 else { return image }
        let scaled = image.applyingFilter("CILanczosScaleTransform", parameters: [kCIInputScaleKey: s, kCIInputAspectRatioKey: 1.0])
        return scaled.transformed(by: CGAffineTransform(translationX: -scaled.extent.minX, y: -scaled.extent.minY))
    }

    // MARK: Developing

    public func develop(_ base: CIImage, kind: InputKind, stock: Stock, seed: UInt64) -> CIImage {
        develop(base, kind: kind, stock: stock, seed: seed, influences: .all)
    }

    /// Develops with only some influences switched on (see `Influences`). `.all` is the normal
    /// develop and gives exactly the same result as `develop(_:kind:stock:seed:)`.
    public func develop(_ base: CIImage, kind: InputKind, stock: Stock, seed: UInt64, influences: Influences) -> CIImage {
        let extent = base.extent
        let width = Double(extent.width)
        let frameScale = width / 4032.0
        let model = FilmModel(stock: stock, input: kind, influences: influences)

        var image = base
        if model.preScale != 1 { image = Self.scale(image, by: model.preScale) }

        // Light in the emulsion, in linear light
        let thresholdScale = kind == .raw ? 0.25 * 1.6 : 1.0
        if influences.contains(.glow) && stock.glow.strength > 0 { image = spill(image, light: stock.glow, thresholdScale: thresholdScale, width: width) }
        if influences.contains(.halation) && stock.halation.strength > 0 { image = spill(image, light: stock.halation, thresholdScale: thresholdScale, width: width) }

        // Film and print
        image = image.applyingFilter("CIColorCubeWithColorSpace", parameters: [
            "inputCubeDimension": Self.cubeDimension,
            "inputCubeData": cube(for: model),
            "inputColorSpace": Self.sRGB,
        ])

        // The print: soft like film, or crisp like a small digital sensor
        let detail = influences.contains(.detail)
        if detail && stock.soften > 0 {
            image = image.clampedToExtent().applyingGaussianBlur(sigma: stock.soften * frameScale).cropped(to: extent)
        }
        if detail && stock.sharpen > 0 {
            image = image.clampedToExtent().applyingFilter("CIUnsharpMask", parameters: [
                kCIInputRadiusKey: 1.6 * max(frameScale, 0.4),
                kCIInputIntensityKey: stock.sharpen,
            ]).cropped(to: extent)
        }

        if influences.contains(.grain) && stock.grain.amount > 0 { image = addGrain(image, grain: stock.grain, frameScale: frameScale, seed: seed) }

        if influences.contains(.vignette) && stock.vignette > 0 {
            image = image.applyingFilter("CIVignette", parameters: [
                kCIInputIntensityKey: stock.vignette,
                kCIInputRadiusKey: 1.6,
            ]).cropped(to: extent)
        }
        return image.cropped(to: extent)
    }

    /// Cubes are cached by every number in the stock, so a stock tuned live on the phone gets its own cube.
    /// The LUT's influence switches are part of the key too. Each cube is 4 MB, so only the last few are kept.
    /// The exposure model gives each frame's stock its own numbers (rounded, so frames shot in similar light
    /// share one), which is why there's room for ten.
    func cube(for model: FilmModel) -> Data {
        let key = Self.cacheKey(model.stock) + "-\(model.input.rawValue)-\(model.influences.intersection(.film).rawValue)"
        if let c = cubes[key] { return c }
        let c = model.cube(dimension: Self.cubeDimension)
        if cubes.count >= 10 { cubes.removeAll() }
        cubes[key] = c
        return c
    }

    static func cacheKey(_ stock: Stock) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(stock) else { return "\(stock.id)-\(stock.version)" }
        return String(decoding: data, as: UTF8.self)
    }

    // MARK: Light spill (halation and glow)

    /// Takes the light above a threshold, spreads it at two radii, tints it and adds it back.
    func spill(_ image: CIImage, light: Light, thresholdScale: Double, width: Double) -> CIImage {
        let extent = image.extent
        let t = light.threshold * thresholdScale
        let y = FilmModel.luma
        let above = image.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputGVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputBVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
            "inputBiasVector": CIVector(x: -t, y: -t, z: -t, w: 0),
        ]).applyingFilter("CIColorClamp", parameters: [
            "inputMinComponents": CIVector(x: 0, y: 0, z: 0, w: 1),
            "inputMaxComponents": CIVector(x: 64, y: 64, z: 64, w: 1),
        ]).clampedToExtent()

        let r = max(light.radius * width, 0.5)
        let near = above.applyingGaussianBlur(sigma: r)
        let far = above.applyingGaussianBlur(sigma: r * 3)
        let k = light.strength * 0.5
        let c = light.color
        func tint(_ img: CIImage) -> CIImage {
            img.applyingFilter("CIColorMatrix", parameters: [
                "inputRVector": CIVector(x: c[0] * k, y: 0, z: 0, w: 0),
                "inputGVector": CIVector(x: 0, y: c[1] * k, z: 0, w: 0),
                "inputBVector": CIVector(x: 0, y: 0, z: c[2] * k, w: 0),
                "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
            ])
        }
        let spread = Self.add(tint(near), tint(far), in: extent)
        return Self.add(spread, image, in: extent)
    }

    // MARK: Grain

    /// Grain sits in the print: strongest in the midtones, sized to the frame rather than the pixel,
    /// mostly monochrome for film, more colourful for a digital sensor.
    func addGrain(_ image: CIImage, grain: Grain, frameScale: Double, seed: UInt64) -> CIImage {
        let extent = image.extent
        // Clumps are sized to the frame. In a small develop (the lab grid, a preview) they'd be smaller than a
        // pixel, so they're drawn a pixel wide and fainter, the way they average out when the full photo is scaled
        // down. Without this a 360 px thumbnail had several times the grain of the full photo (Noah, Dec 2: "the
        // model in library view shows the grain much stronger for some reason - don't want this to be the case").
        let clump = grain.size * frameScale
        let px = max(1, clump)
        let amount = grain.amount * pow(min(1, clump), 0.8)   // 0.8: matches a full frame scaled down (--selftest)
        let ox = Double(seed % 9973) * 7, oy = Double((seed / 9973) % 9973) * 7

        // Uniform noise upsampled to the clump size and rounded off
        var noise = CIFilter(name: "CIRandomGenerator")!.outputImage!
            .transformed(by: CGAffineTransform(translationX: ox, y: oy))
            .transformed(by: CGAffineTransform(scaleX: px, y: px))
            .applyingGaussianBlur(sigma: px * 0.45)
            // The generator's alpha is random too. Left in, every later filter divides colour by it and the grain
            // brightens the photo (Dec 1: +10 levels at mid grey on Blush, then called Day). Alpha 1 keeps the noise centred.
            .settingAlphaOne(in: extent)

        let c = grain.color, m = 1 - c
        noise = noise.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: 1, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: m, y: c, z: 0, w: 0),
            "inputBVector": CIVector(x: m, y: 0, z: c, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
        ])

        // Centre on 0.5 for a linear-light blend: result = base + amount * normalised noise
        let k = amount / Self.noiseSD / 2
        let b = 0.5 - 0.5 * k
        let grainImage = noise.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: k, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: k, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: k, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
            "inputBiasVector": CIVector(x: b, y: b, z: b, w: 0),
        ]).cropped(to: extent)

        let encoded = image.applyingFilter("CILinearToSRGBToneCurve")
        let y = FilmModel.luma
        let luminance = encoded.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputGVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputBVector": CIVector(x: y[0], y: y[1], z: y[2], w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
        ])
        let f = grain.floor
        let curve = CIVector(x: f, y: 4 * (1 - f), z: -4 * (1 - f), w: 0)
        let mask = luminance.applyingFilter("CIColorPolynomial", parameters: [
            "inputRedCoefficients": curve, "inputGreenCoefficients": curve, "inputBlueCoefficients": curve,
            "inputAlphaCoefficients": CIVector(x: 1, y: 0, z: 0, w: 0),
        ])
        let grey = CIImage(color: CIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1, colorSpace: Self.linear)!).cropped(to: extent)
        let masked = grainImage.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: grey,
            kCIInputMaskImageKey: mask,
        ])
        let grained = masked.applyingFilter("CILinearLightBlendMode", parameters: [kCIInputBackgroundImageKey: encoded])
        return grained.applyingFilter("CISRGBToneCurveToLinear").cropped(to: extent)
    }

    /// Standard deviation of the upsampled, softened uniform noise, measured by `selfTest`.
    static var noiseSD = 0.136

    // MARK: Helpers

    static func scale(_ image: CIImage, by s: Double) -> CIImage {
        image.applyingFilter("CIColorMatrix", parameters: [
            "inputRVector": CIVector(x: s, y: 0, z: 0, w: 0),
            "inputGVector": CIVector(x: 0, y: s, z: 0, w: 0),
            "inputBVector": CIVector(x: 0, y: 0, z: s, w: 0),
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 1),
        ])
    }

    /// Adds two opaque images. CIAdditionCompositing also adds the alphas (1 + 1 = 2), which later
    /// filters would read as "premultiplied" and halve, so alpha is reset to 1 (checked by --selftest).
    static func add(_ a: CIImage, _ b: CIImage, in extent: CGRect) -> CIImage {
        a.applyingFilter("CIAdditionCompositing", parameters: [kCIInputBackgroundImageKey: b])
            .cropped(to: extent)
            .settingAlphaOne(in: extent)
    }

    // MARK: Output

    public func writeJPEG(_ image: CIImage, to url: URL, quality: Double = 0.92) throws {
        try context.writeJPEGRepresentation(of: image, to: url, colorSpace: Self.sRGB,
                                            options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: quality])
    }

    /// Reads one pixel back as linear floats (for tests).
    public func pixel(_ image: CIImage, at point: CGPoint = .zero) -> [Float] {
        var px = [Float](repeating: 0, count: 4)
        context.render(image, toBitmap: &px, rowBytes: 16, bounds: CGRect(origin: point, size: CGSize(width: 1, height: 1)),
                       format: .RGBAf, colorSpace: Self.linear)
        return px
    }
}

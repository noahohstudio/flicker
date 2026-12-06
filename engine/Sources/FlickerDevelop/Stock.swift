import Foundation

/// A film stock: every number that decides how a frame develops.
/// Stocks are plain data so they can be versioned, tuned in the Look Lab and shipped as files.
public struct Stock: Codable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var version: Int

    // Light, before the film sees it
    public var exposure: Double            // EV bias. Negative film likes a little extra light.
    public var warmth: Double              // -1…1, a fixed colour balance like daylight film (+ = warmer)
    public var tint: Double                // -1…1, green (-) to magenta (+)
    public var nativeKelvin: Double        // RAW only: the light the film is balanced for
    public var rawAdaptation: Double       // RAW only: 0 keeps the film's balance, 1 neutralises like the iPhone

    // Colour response
    public var monochrome: Bool
    public var mix: [Double]               // B&W channel sensitivity [r, g, b]
    public var matrix: [Double]            // 3×3 row-major, applied in linear light (dye layer crosstalk)
    public var saturation: Double          // chroma in linear light

    // Tone: the negative-and-print curve, per channel
    public var curve: ToneCurve
    public var crossover: [Double]         // per-channel pivot shift in stops: highlights and shadows tint differently
    public var channelContrast: [Double]   // per-channel contrast multiplier
    public var shadowTint: [Double]        // display-space colour added in the shadows
    public var highlightTint: [Double]     // display-space colour added in the highlights
    public var displaySaturation: Double

    // Texture and optics
    public var halation: Light             // red-orange glow around bright light (film base reflection)
    public var glow: Light                 // neutral bloom: the "glowy" softness of a print
    public var grain: Grain
    public var soften: Double              // blur in px at a 4032 px wide frame
    public var sharpen: Double             // unsharp-mask intensity (digicam edge crispness)
    public var vignette: Double

    // Skin, optional: stocks saved before Dec 2 have none and still decode
    public var skin: SkinTone? = nil
}

/// Protects skin. Only orange-red hues are touched: their colour is calmed and turned a little, fading out to
/// nothing `width` degrees either side of `hue`. Everything else in the frame keeps the stock's colour.
public struct SkinTone: Codable, Sendable {
    public var hue: Double                 // centre, degrees of linear-light hue (0 red, 60 yellow)
    public var width: Double               // degrees either side where the effect fades out
    public var saturation: Double          // colour at the centre, × (1 = unchanged)
    public var turn: Double                // degrees to turn skin hues: + toward yellow, − toward pink

    public init(hue: Double, width: Double, saturation: Double, turn: Double) {
        self.hue = hue
        self.width = width
        self.saturation = saturation
        self.turn = turn
    }
}

public struct ToneCurve: Codable, Sendable {
    public var black: Double               // printed black, display-encoded (lifted blacks read as film)
    public var white: Double               // printed white, display-encoded
    public var toe: Double                 // contrast below the pivot, per stop
    public var shoulder: Double            // contrast above the pivot, per stop (lower = longer highlight latitude)
    public var pivot: Double               // stops from mid grey where the curve is centred
}

public struct Light: Codable, Sendable {
    public var threshold: Double           // linear level where light starts to spill (processed-image units)
    public var strength: Double
    public var radius: Double              // fraction of frame width
    public var color: [Double]             // [r, g, b]
    public static let none = Light(threshold: 1, strength: 0, radius: 0, color: [1, 1, 1])
}

public struct Grain: Codable, Sendable {
    public var amount: Double              // standard deviation in display code values at midtones
    public var size: Double                // clump size in px at a 4032 px wide frame (scales with the frame, not the pixels)
    public var color: Double               // 0 = monochrome grain, 1 = independent per channel
    public var floor: Double               // grain left in deep shadows and bright highlights, relative to midtones
}

public extension Stock {
    static let identity: [Double] = [1, 0, 0, 0, 1, 0, 0, 0, 1]

    /// Everyday colour. Warm, gentle saturation, glowing highlights, fine visible grain.
    /// North stars: Kodak Portra 400 and Gold 200 printed warm. References 01, 03, 05, 07, 08, 10.
    static let day = Stock(
        id: "day", name: "Blush", version: 2,
        exposure: 0.30, warmth: 0.22, tint: 0.02, nativeKelvin: 5500, rawAdaptation: 0.55,
        monochrome: false, mix: [0.2126, 0.7152, 0.0722],
        matrix: [1.00, 0.03, -0.03,
                 0.00, 1.00, 0.00,
                 0.02, 0.00, 0.98],
        saturation: 0.88,
        curve: ToneCurve(black: 0.035, white: 0.965, toe: 0.80, shoulder: 0.62, pivot: 0.15),
        crossover: [-0.04, 0.0, 0.06], channelContrast: [1.03, 1.0, 0.92],
        shadowTint: [-0.004, 0.004, 0.012], highlightTint: [0.012, 0.004, -0.012],
        displaySaturation: 1.0,
        halation: Light(threshold: 0.78, strength: 0.30, radius: 0.004, color: [1.0, 0.38, 0.12]),
        glow: Light(threshold: 0.62, strength: 0.10, radius: 0.018, color: [1, 1, 1]),
        grain: Grain(amount: 0.022, size: 1.5, color: 0.30, floor: 0.25),
        soften: 0.7, sharpen: 0, vignette: 0.25)

    /// Black and white. Soft, glowing, grainy, lower contrast, a warm-toned print.
    /// North stars: Ilford HP5 Plus and Kodak Tri-X on warm fibre paper. References 04, 06, 09.
    static let mono = Stock(
        id: "mono", name: "Mono", version: 2,
        exposure: 0.0, warmth: 0, tint: 0, nativeKelvin: 5500, rawAdaptation: 0.8,
        monochrome: true, mix: [0.30, 0.56, 0.14],
        matrix: identity, saturation: 1,
        curve: ToneCurve(black: 0.025, white: 0.95, toe: 1.10, shoulder: 0.70, pivot: 0.30),
        crossover: [0, 0, 0], channelContrast: [1, 1, 1],
        shadowTint: [0, 0, 0], highlightTint: [0.010, 0.004, -0.008],
        displaySaturation: 1.0,
        halation: .none,
        glow: Light(threshold: 0.58, strength: 0.17, radius: 0.020, color: [1, 1, 1]),
        grain: Grain(amount: 0.036, size: 1.9, color: 0, floor: 0.30),
        soften: 0.9, sharpen: 0, vignette: 0.30)

    /// 2000s digicam. Punchy, vivid, crisp, little grain, no glow, highlights that clip like a small sensor.
    /// North stars: early-2000s CCD compacts (Canon PowerShot / IXUS, Sony Cyber-shot).
    static let digi = Stock(
        id: "digi", name: "Color", version: 2,
        exposure: -0.1, warmth: -0.10, tint: -0.02, nativeKelvin: 5500, rawAdaptation: 0.9,
        monochrome: false, mix: [0.2126, 0.7152, 0.0722],
        matrix: [1.00, 0.00, 0.00,
                 -0.01, 0.985, 0.025,
                 0.00, 0.01, 0.99],
        saturation: 1.08,
        curve: ToneCurve(black: 0.0, white: 1.0, toe: 1.0, shoulder: 0.95, pivot: 0.10),
        crossover: [0, 0, 0], channelContrast: [1.0, 1.0, 1.0],
        shadowTint: [0, 0, 0], highlightTint: [0, 0, 0],
        displaySaturation: 1.02,
        halation: .none, glow: .none,
        grain: Grain(amount: 0.010, size: 1.0, color: 0.7, floor: 0.6),
        soften: 0, sharpen: 0.55, vignette: 0)

    static let all: [Stock] = [.day, .mono, .digi]
}

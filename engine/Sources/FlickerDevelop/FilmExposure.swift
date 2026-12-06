import Foundation
import ImageIO

// How exposure plays with film, and how low light shows.
//
// The iPhone always captures a well-exposed digital frame, a little under (the headroom bias) to keep the
// highlights. The develop first undoes that bias, so the frame starts from a normal exposure. Then it asks what
// the film would have got:
//
//   - the exposure the person chose on the dial (film exposure, ±2 EV), and
//   - in dim light, how far under a simple film camera would have been. A 400 speed film at f/2.8 and 1/30 s,
//     the slowest shutter you can hand-hold, needs a scene of about EV 5.9. Below that the film is under.
//
// The two add up to the film's exposure, from 3 stops under to 2 over. Like a lab printing a negative, most of the
// brightness change is rescued: only 30% of it shows on film stocks. What does show is the character:
//
//   under: more and coarser grain, milky lifted blacks, flatter shadows, weaker colour, a slight shadow cast,
//          lights in the frame bloom a little more.
//   over:  finer grain, softer highlights, paler pastel colour.
//
// Color (id digi) is a digital camera, so it does what a small sensor does: noisy, smeary and duller when under, highlights
// that clip harder when over, and more of the brightness change shows.
//
// Guardrails, so every press is worth it: the visible brightness never moves more than −0.75 / +0.5 EV, the
// character stops growing at 3 stops under and 2 over, and the capture bias is always undone. A frame can be
// moodier or paler. It can never be ruined.

/// What the camera did for one frame, read from its EXIF.
public struct CaptureInfo: Codable, Sendable, Hashable {
    public var exposureTime: Double        // seconds
    public var iso: Double
    public var fNumber: Double
    public var bias: Double                // the exposure bias the camera was set to, EV

    public init(exposureTime: Double, iso: Double, fNumber: Double, bias: Double) {
        self.exposureTime = exposureTime
        self.iso = iso
        self.fNumber = fNumber
        self.bias = bias
    }

    /// How bright the scene was, as the light meter saw it (EV at ISO 100). The bias is added back, because a
    /// frame shot at −⅔ got ⅔ stop less light than the scene called for.
    public var sceneEV100: Double {
        log2(fNumber * fNumber / exposureTime) - log2(iso / 100) + bias
    }

    /// Reads ExposureTime, ISOSpeedRatings, FNumber and ExposureBiasValue. Works for DNG, HEIC and JPEG.
    public static func read(_ url: URL) -> CaptureInfo? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let exif = props[kCGImagePropertyExifDictionary as String] as? [String: Any],
              let t = (exif[kCGImagePropertyExifExposureTime as String] as? NSNumber)?.doubleValue, t > 0,
              let n = (exif[kCGImagePropertyExifFNumber as String] as? NSNumber)?.doubleValue, n > 0 else { return nil }
        let isoList = exif[kCGImagePropertyExifISOSpeedRatings as String] as? [NSNumber]
        let iso = isoList?.first?.doubleValue ?? 100
        let bias = (exif[kCGImagePropertyExifExposureBiasValue as String] as? NSNumber)?.doubleValue ?? 0
        return CaptureInfo(exposureTime: t, iso: max(iso, 1), fNumber: n, bias: bias)
    }
}

/// How a stock answers to exposure: the camera it imagines, how much brightness change shows, the shadow cast.
public struct ExposureResponse: Sendable {
    public var digital: Bool
    public var speed: Double               // ISO of the film or sensor
    public var aperture: Double
    public var slowestShutter: Double      // seconds: the slowest you can hand-hold
    public var shownChosen: Double         // share of the dialled exposure that shows as brightness
    public var shownLowLight: Double       // share of the low-light shortfall that shows as brightness
    public var shadowCast: [Double]        // display-space colour added in the shadows, per stop under

    /// The dimmest scene the imagined camera exposes properly (EV at ISO 100). 400 film, f/2.8, 1/30 s: about 5.9.
    public var minSceneEV100: Double {
        log2(aperture * aperture / slowestShutter) - log2(speed / 100)
    }

    public static func of(_ stock: Stock) -> ExposureResponse {
        if stock.id.hasPrefix("digi") {
            // A small-sensor compact turns its gain up in the dark: little of the shortfall shows as darkness,
            // it shows as noise. Exposure compensation on a digital camera shows more directly.
            return ExposureResponse(digital: true, speed: 400, aperture: 2.8, slowestShutter: 1.0 / 30,
                                    shownChosen: 0.6, shownLowLight: 0.25, shadowCast: [0, 0, 0])
        }
        // Underexposed colour negative goes cool and a little green in the shadows. Black and white has no cast.
        let cast: [Double] = stock.monochrome ? [0, 0, 0] : [-0.006, 0.004, 0.003]
        return ExposureResponse(digital: false, speed: 400, aperture: 2.8, slowestShutter: 1.0 / 30,
                                shownChosen: 0.3, shownLowLight: 0.3, shadowCast: cast)
    }
}

/// The exposure one frame's film got.
public struct FilmExposure: Codable, Sendable, Hashable {
    /// The digital capture's own bias (the headroom). Always undone.
    public var captureBias: Double
    /// The film exposure chosen on the dial, EV.
    public var chosen: Double
    /// The scene's brightness, if known. Nil means no low-light shortfall.
    public var sceneEV100: Double?

    public init(captureBias: Double, chosen: Double, sceneEV100: Double?) {
        self.captureBias = captureBias
        self.chosen = chosen
        self.sceneEV100 = sceneEV100
    }

    /// From a frame's EXIF. The capture bias comes from the EXIF too unless given.
    public init(capture: CaptureInfo?, chosen: Double, captureBias: Double? = nil) {
        self.captureBias = captureBias ?? capture?.bias ?? 0
        self.chosen = chosen
        self.sceneEV100 = capture?.sceneEV100
    }

    public static let limits: ClosedRange<Double> = -3...2
    public static let shownLimits: ClosedRange<Double> = -0.75...0.5

    /// Stops under in dim light, 0 in good light. A soft knee half a stop either side of the camera's limit, so
    /// the look comes on gradually rather than at one exact brightness. Rounded to quarter stops, so neighbouring
    /// frames share a film cube.
    public func lowLight(_ r: ExposureResponse) -> Double {
        guard let ev = sceneEV100 else { return 0 }
        let d = r.minSceneEV100 - ev, k = 0.5
        let u = d >= k ? d : (d <= -k ? 0 : (d + k) * (d + k) / (4 * k))
        return (min(u, 3) * 4).rounded() / 4
    }

    /// The film's total exposure, from 3 under to 2 over.
    public func total(_ r: ExposureResponse) -> Double {
        min(max(chosen - lowLight(r), Self.limits.lowerBound), Self.limits.upperBound)
    }

    /// How much brighter or darker the developed frame looks than a normal exposure, EV.
    public func shown(_ r: ExposureResponse) -> Double {
        let v = r.shownChosen * chosen - r.shownLowLight * lowLight(r)
        return min(max(v, Self.shownLimits.lowerBound), Self.shownLimits.upperBound)
    }
}

/// What the exposure did to a stock, for showing in the lab.
public struct ExposureReport: Sendable {
    public var sceneEV100: Double?
    public var lowLight: Double            // stops under from dim light
    public var total: Double               // the film's exposure
    public var shown: Double               // brightness change that shows
    public var grain: Double               // grain amount, × the stock's own
}

public extension Stock {
    /// This stock as it develops one frame: the capture bias undone, the film's exposure applied, and the
    /// character of under- or overexposure folded into the stock's own numbers. Returns a new stock, so the stock
    /// itself (and its saved tuning) never changes.
    func exposed(_ e: FilmExposure) -> Stock {
        let r = ExposureResponse.of(self)
        let total = e.total(r)
        let u = max(0, -total), o = max(0, total)
        var s = self
        s.exposure += -e.captureBias + e.shown(r)

        if r.digital {
            // Under: the gain goes up. Colour noise, smeared detail, duller colour, deeper blacks.
            s.grain.amount *= 1 + 0.6 * u
            s.grain.color = min(1, s.grain.color + 0.1 * u)
            s.grain.size *= 1 + 0.08 * u
            s.sharpen *= max(0, 1 - 0.2 * u)
            s.soften += 0.3 * u
            s.saturation *= 1 - 0.08 * u
            s.curve.toe *= 1 + 0.05 * u
            // Over: a small sensor clips. A harder shoulder runs bright things into white sooner.
            s.curve.shoulder *= 1 + 0.15 * o
            return s
        }

        // Under: the negative is thin. Grain shows, blacks print milky, shadows flatten and go a little cool.
        s.grain.amount *= 1 + 0.35 * u
        s.grain.size *= 1 + 0.1 * u
        s.curve.black += min(0.01 * u, 0.03)
        s.curve.toe *= 1 - 0.08 * u
        s.saturation *= 1 - 0.06 * u
        for i in 0..<3 { s.shadowTint[i] += r.shadowCast[i] * u }
        s.halation.strength *= 1 + 0.2 * u
        // Over: the negative is dense. Finer grain, a longer and softer shoulder, paler colour.
        s.grain.amount *= 1 - 0.15 * o
        s.curve.shoulder *= 1 - 0.1 * o
        s.curve.toe *= 1 - 0.05 * o
        s.saturation *= 1 - 0.04 * o
        return s
    }

    /// The numbers behind `exposed(_:)`, for the lab's info line.
    func exposureReport(_ e: FilmExposure) -> ExposureReport {
        let r = ExposureResponse.of(self)
        let developed = exposed(e)
        return ExposureReport(sceneEV100: e.sceneEV100, lowLight: e.lowLight(r), total: e.total(r), shown: e.shown(r),
                              grain: grain.amount > 0 ? developed.grain.amount / grain.amount : 1)
    }
}

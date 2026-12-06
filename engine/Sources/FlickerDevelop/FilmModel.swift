import Foundation

/// Where a frame came from. RAW is scene-linear sensor data with highlights above white;
/// processed is Apple's finished photo, which we partly "un-tone-map" before developing.
public enum InputKind: String, Sendable {
    case raw
    case processed
}

/// The per-pixel film model: exposure, colour balance, dye crosstalk, the negative-and-print
/// tone curve per channel, and print toning. It is evaluated once per stock into a 3D LUT,
/// so on the phone it costs one texture lookup per pixel.
public struct FilmModel: Sendable {
    public let stock: Stock
    public let input: InputKind
    /// Which of the LUT's influences are on (`.balance`, `.color`, `.tone`, `.printToning`).
    /// Others in the set are ignored here; the Developer applies them around the LUT.
    public let influences: Influences

    public init(stock: Stock, input: InputKind) {
        self.init(stock: stock, input: input, influences: .all)
    }

    public init(stock: Stock, input: InputKind, influences: Influences) {
        self.stock = stock
        self.input = input
        self.influences = influences
    }

    /// RAW highlights go well above 1.0, so they are scaled down to fit the LUT's input range.
    public var preScale: Double { input == .raw ? 0.25 : 1.0 }

    static let luma: [Double] = [0.2126, 0.7152, 0.0722]

    static func decode(_ v: Double) -> Double {
        v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    static func encode(_ v: Double) -> Double {
        v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055
    }

    /// Apple's processed photos compress highlights into the top of the range.
    /// Expanding them back gives the film shoulder something to roll off.
    static func inverseToneMap(_ l: Double) -> Double {
        let x = min(max(l, 0), 0.995)
        return x / (1 - 0.8 * x)
    }

    /// The exact inverse of `inverseToneMap`: with the tone curve off, a processed photo goes back
    /// to display the way it came in, so no influences at all leaves it unchanged.
    static func toneMap(_ x: Double) -> Double {
        let v = max(x, 0)
        return v / (1 + 0.8 * v)
    }

    /// With the tone curve off: linear light straight to display. RAW is shown as scene-linear,
    /// clipped at white; a processed photo gets Apple's highlight compression back.
    func untoned(_ x: Double) -> Double {
        Self.encode(min(input == .processed ? Self.toneMap(x) : max(x, 0), 1))
    }

    func curve(_ x: Double, channel: Int) -> Double {
        curve(x, channel: channel, toned: true)
    }

    /// `toned` adds print toning's per-channel crossover and contrast; without it every channel
    /// shares the one curve.
    func curve(_ x: Double, channel: Int, toned: Bool) -> Double {
        let c = stock.curve
        let stops = log2(max(x, 1e-6) / 0.18)
        let d = toned ? stops - (c.pivot + stock.crossover[channel]) : stops - c.pivot
        let k = toned ? (d < 0 ? c.toe : c.shoulder) * stock.channelContrast[channel] : (d < 0 ? c.toe : c.shoulder)
        let s = 1 / (1 + exp(-k * d))
        return c.black + (c.white - c.black) * s
    }

    /// Linear RGB in (already divided by `preScale`), display-encoded RGB out.
    public func evaluate(_ input: [Double]) -> [Double] {
        var c = input.map { max($0, 0) }
        if self.input == .processed { c = c.map(Self.inverseToneMap) }

        // Exposure and the film's fixed colour balance
        if influences.contains(.balance) {
            let gain = pow(2, stock.exposure)
            let w = stock.warmth, t = stock.tint
            c[0] *= gain * (1 + 0.14 * w + 0.03 * t)
            c[1] *= gain * (1 - 0.06 * t)
            c[2] *= gain * (1 - 0.14 * w + 0.03 * t)
        }

        // Dye layer crosstalk
        if influences.contains(.color) {
            let m = stock.matrix
            c = [m[0] * c[0] + m[1] * c[1] + m[2] * c[2],
                 m[3] * c[0] + m[4] * c[1] + m[5] * c[2],
                 m[6] * c[0] + m[7] * c[1] + m[8] * c[2]].map { max($0, 0) }

            if stock.monochrome {
                let v = stock.mix[0] * c[0] + stock.mix[1] * c[1] + stock.mix[2] * c[2]
                c = [v, v, v]
            } else {
                let l = Self.luma[0] * c[0] + Self.luma[1] * c[1] + Self.luma[2] * c[2]
                c = c.map { max(l + ($0 - l) * stock.saturation, 0) }
                if let skin = stock.skin { c = Self.protect(c, skin) }
            }
        }

        // Negative and print, per channel
        let toned = influences.contains(.printToning)
        var y = influences.contains(.tone)
            ? (0..<3).map { curve(c[$0], channel: $0, toned: toned) }
            : c.map(untoned)

        // Print toning
        if toned {
            let ly = Self.luma[0] * y[0] + Self.luma[1] * y[1] + Self.luma[2] * y[2]
            let sh = (1 - ly) * (1 - ly), hi = ly * ly
            for i in 0..<3 { y[i] += stock.shadowTint[i] * sh + stock.highlightTint[i] * hi }

            if !stock.monochrome && stock.displaySaturation != 1 {
                let l2 = Self.luma[0] * y[0] + Self.luma[1] * y[1] + Self.luma[2] * y[2]
                y = y.map { l2 + ($0 - l2) * stock.displaySaturation }
            }
        }
        return y.map { min(max($0, 0), 1) }
    }

    /// Calms and turns skin hues. Hue is measured around the grey axis in linear light (0° red, 60° yellow);
    /// the weight is a smooth bump that is 1 at `skin.hue` and 0 beyond `skin.width` either side.
    static func protect(_ c: [Double], _ skin: SkinTone) -> [Double] {
        let m = (c[0] + c[1] + c[2]) / 3
        let d = [c[0] - m, c[1] - m, c[2] - m]
        guard abs(d[0]) + abs(d[1]) + abs(d[2]) > 1e-9 else { return c }
        let hue = atan2(sqrt(3) * (c[1] - c[2]), 2 * c[0] - c[1] - c[2]) * 180 / .pi
        var off = abs(hue - skin.hue).truncatingRemainder(dividingBy: 360)
        if off > 180 { off = 360 - off }
        guard off < skin.width else { return c }
        let w = 0.5 * (1 + cos(.pi * off / skin.width))

        // Turn around the grey axis (Rodrigues; d is already perpendicular to it)
        let t = skin.turn * w * .pi / 180
        let k = 1 / sqrt(3.0)
        let cross = [(d[2] - d[1]) * k, (d[0] - d[2]) * k, (d[1] - d[0]) * k]
        let turned = (0..<3).map { m + d[$0] * cos(t) + cross[$0] * sin(t) }

        // Calm the colour around its own brightness
        let l = luma[0] * turned[0] + luma[1] * turned[1] + luma[2] * turned[2]
        let s = 1 - w * (1 - skin.saturation)
        return turned.map { max(l + ($0 - l) * s, 0) }
    }

    /// The LUT, laid out for CIColorCubeWithColorSpace with an sRGB-encoded input domain:
    /// RGBA Float32, red varying fastest.
    public func cube(dimension n: Int = 64) -> Data {
        var data = [Float](repeating: 0, count: n * n * n * 4)
        let step = 1.0 / Double(n - 1)
        for b in 0..<n {
            for g in 0..<n {
                for r in 0..<n {
                    let lin = [Self.decode(Double(r) * step),
                               Self.decode(Double(g) * step),
                               Self.decode(Double(b) * step)].map { $0 / preScale }
                    let o = evaluate(lin)
                    let i = ((b * n + g) * n + r) * 4
                    data[i] = Float(o[0]); data[i + 1] = Float(o[1]); data[i + 2] = Float(o[2]); data[i + 3] = 1
                }
            }
        }
        return data.withUnsafeBufferPointer { Data(buffer: $0) }
    }
}

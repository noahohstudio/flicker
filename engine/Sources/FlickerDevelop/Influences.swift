import Foundation

/// The influences a develop applies, so a frame can be developed with only some of them switched on
/// (to see and explain what each one does). `.all` is the normal develop.
///
/// The first four are baked into the film LUT; the rest are image operations around it.
/// In the engine, halation and glow run before the LUT (light spills in the emulsion before the
/// film responds); `stages` lists them after it so each change can be seen on its own.
public struct Influences: OptionSet, Sendable, Hashable {
    public let rawValue: UInt16
    public init(rawValue: UInt16) { self.rawValue = rawValue }

    /// The film's fixed white balance (warmth, tint) and its exposure bias. On RAW, also how far
    /// the white balance is pulled toward the film's native Kelvin.
    public static let balance = Influences(rawValue: 1 << 0)
    /// Dye-layer crosstalk (the matrix) and saturation; for black and white, the channel mix.
    public static let color = Influences(rawValue: 1 << 1)
    /// The negative-and-print tone curve: black, white, toe, shoulder, pivot.
    public static let tone = Influences(rawValue: 1 << 2)
    /// Print toning: crossover, channel contrast, shadow and highlight tints, display saturation.
    public static let printToning = Influences(rawValue: 1 << 3)
    /// Red-orange spill around bright light (film base reflection).
    public static let halation = Influences(rawValue: 1 << 4)
    /// Neutral bloom around highlights.
    public static let glow = Influences(rawValue: 1 << 5)
    /// Softness or sharpness, whichever the stock uses.
    public static let detail = Influences(rawValue: 1 << 6)
    public static let grain = Influences(rawValue: 1 << 7)
    public static let vignette = Influences(rawValue: 1 << 8)

    /// Everything baked into the film LUT.
    public static let film: Influences = [.balance, .color, .tone, .printToning]
    /// The normal develop.
    public static let all: Influences = [.film, .halation, .glow, .detail, .grain, .vignette]

    /// Each influence on its own, in the order a stage-by-stage develop switches them on.
    /// `slug` is short and file-name safe; `title` is for people.
    public static let stages: [(slug: String, title: String, influence: Influences)] = [
        ("balance", "Film white balance and exposure", .balance),
        ("colour", "Colour crosstalk and saturation", .color),
        ("tone", "Tone curve", .tone),
        ("print", "Print toning", .printToning),
        ("halation", "Halation", .halation),
        ("glow", "Glow", .glow),
        ("detail", "Softness or sharpness", .detail),
        ("grain", "Grain", .grain),
        ("vignette", "Vignette", .vignette),
    ]

    /// The influences switched on after the first `count` stages (0 = none, `stages.count` = `.all`).
    public static func cumulative(_ count: Int) -> Influences {
        stages.prefix(max(0, count)).reduce(into: Influences()) { $0.formUnion($1.influence) }
    }
}

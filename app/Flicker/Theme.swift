import CoreText
import SwiftUI

/// Flecker's design system, from design/ui/ui.css (December 3): a black ground so the photos are the only light,
/// fibre-paper greys for words, three type sizes, five spaces, two eases.
enum Ink {
    static let black = Color.black
    /// Fibre-paper grey, never white: the photos stay brightest.
    static let one = Color(red: 0xd6 / 255, green: 0xd2 / 255, blue: 0xcb / 255)
    static let two = Color(red: 0x8f / 255, green: 0x8b / 255, blue: 0x84 / 255)
    static let three = Color(red: 0x5d / 255, green: 0x5a / 255, blue: 0x55 / 255)
    static let rule = Color(red: 0x1f / 255, green: 0x1e / 255, blue: 0x1c / 255)
    static let wash = Color(red: 214 / 255, green: 210 / 255, blue: 203 / 255).opacity(0.085)
}

/// Three type sizes, no more (Noah, December 3: "15, 18 and 28").
enum Size {
    static let small: CGFloat = 15
    static let body: CGFloat = 18
    static let large: CGFloat = 28
}

/// Five spaces (Noah, December 3: "we should list consistent buffer sizes").
enum Space {
    static let s1: CGFloat = 4     // between photos
    static let s2: CGFloat = 8     // photos to the edge of the glass; a label to its line
    static let s3: CGFloat = 12    // inside a section
    static let s4: CGFloat = 20    // words to the edge of the glass; a section's padding
    static let s5: CGFloat = 32    // between sections
}

/// Two eases (Noah, December 3: "and motion eases").
enum Ease {
    /// Anything that moves, opens or slides: cubic-bezier(0.65, 0, 0.35, 1).
    static func move(_ seconds: Double = 0.4) -> Animation { .timingCurve(0.65, 0, 0.35, 1, duration: seconds) }
    /// Anything that appears or goes.
    static func fade(_ seconds: Double = 0.5) -> Animation { .linear(duration: seconds) }
    static let quick = 0.2     // a touch answered
    static let slide = 0.4     // a sheet, the details, a photo sliding
    static let appear = 0.5    // a photo coming in
    static let open = 1.6      // a new roll opening in the library (Noah, December 3, on Reveal v9: "Yes, v9")
}

/// EB Garamond, upright, regular and medium only (Noah, December 3). Never italics (Noah, December 2).
/// The app carries the variable font and sets its weight axis, with lining figures, as the pages do.
enum Garamond {
    private static let base: CTFontDescriptor? = {
        guard let url = Bundle.main.url(forResource: "EBGaramond", withExtension: "ttf") else { return nil }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        let list = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor]
        return list?.first
    }()

    private static let weightAxis = NSNumber(value: 0x7767_6874)   // 'wght'

    /// How far the first baseline sits below the top of a line of words at this size.
    static func ascent(_ size: CGFloat) -> CGFloat {
        guard let base else { return size * 0.8 }
        return CTFontGetAscent(CTFontCreateWithFontDescriptor(base, size, nil))
    }

    /// The height SwiftUI gives one line of words at this size, before any line spacing.
    static func lineHeight(_ size: CGFloat) -> CGFloat {
        guard let base else { return size * 1.3 }
        let f = CTFontCreateWithFontDescriptor(base, size, nil)
        return CTFontGetAscent(f) + CTFontGetDescent(f) + CTFontGetLeading(f)
    }

    static func font(_ size: CGFloat, medium: Bool = false) -> Font {
        guard let base else { return .system(size: size, design: .serif) }
        var d = CTFontDescriptorCreateCopyWithVariation(base, weightAxis, medium ? 500 : 400)
        let lining: [CFString: Any] = [kCTFontOpenTypeFeatureTag: "lnum", kCTFontOpenTypeFeatureValue: 1]
        d = CTFontDescriptorCreateCopyWithAttributes(d, [kCTFontFeatureSettingsAttribute: [lining]] as CFDictionary)
        return Font(CTFontCreateWithFontDescriptor(d, size, nil))
    }
}

extension View {
    /// Words in Flecker's type: a size from the three, regular or medium, in one of the greys.
    func type(_ size: CGFloat, _ color: Color = Ink.one, medium: Bool = false) -> some View {
        font(Garamond.font(size, medium: medium)).foregroundStyle(color)
    }
}

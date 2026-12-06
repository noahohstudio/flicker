import SwiftUI

/// Flicker Lab: the prototype for tuning the film engine on a real iPhone.
/// It shoots Bayer RAW plus Apple's processed photo, develops right away (no Monday wait), and lets you move
/// every number in a stock live. Tuned stocks are kept on the phone and can be copied out as JSON.
/// (Noah, Dec 1: "lets aim to have a prototype engine on my iphone by tonight, and play around with different
/// settings for photographs.")
@main
struct FlickerLabApp: App {
    @StateObject private var library = FrameLibrary()
    @StateObject private var tuning = Tuning()

    var body: some Scene {
        WindowGroup {
            CameraScreen()
                .environmentObject(library)
                .environmentObject(tuning)
                .preferredColorScheme(.dark)
                .tint(Ink.primary)
        }
    }
}

/// The working-page palette ("inverted Palit"): neutral greys, light type, no accent colour.
enum Ink {
    static let paper = Color(red: 0x1D / 255, green: 0x1D / 255, blue: 0x1F / 255)
    static let primary = Color(red: 0xF5 / 255, green: 0xF5 / 255, blue: 0xF7 / 255)
    static let secondary = Color(red: 0xA1 / 255, green: 0xA1 / 255, blue: 0xA6 / 255)
    static let tertiary = Color(red: 0x86 / 255, green: 0x86 / 255, blue: 0x8B / 255)
    static let rule = Color(red: 0x38 / 255, green: 0x38 / 255, blue: 0x3A / 255)
}

extension Font {
    static func light(_ size: CGFloat) -> Font { .system(size: size, weight: .light).monospacedDigit() }
}

/// Exposure in thirds of a stop: "0 EV", "−⅔ EV", "+1 ⅓ EV".
func evText(_ v: Double) -> String {
    let thirds = Int((v * 3).rounded())
    if thirds == 0 { return "0 EV" }
    let whole = abs(thirds) / 3, rest = abs(thirds) % 3
    let frac = rest == 0 ? "" : (rest == 1 ? "⅓" : "⅔")
    return (thirds < 0 ? "−" : "+") + (whole == 0 ? "" : "\(whole)") + (whole != 0 && !frac.isEmpty ? " " : "") + frac + " EV"
}

/// A signed number with a real minus sign.
func signed(_ v: Double, _ format: String = "%.2f") -> String {
    abs(v) < 0.005 ? "0" : (v < 0 ? "−" : "+") + String(format: format, abs(v))
}

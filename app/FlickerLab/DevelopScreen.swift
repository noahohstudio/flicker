import FlickerDevelop
import SwiftUI
import UIKit

/// One frame, developed live. Every number in the stock has a slider; moving one re-develops the frame and
/// keeps the change for that stock on this phone. Hold the photo to see Apple's own version.
struct DevelopScreen: View {
    @EnvironmentObject var library: FrameLibrary
    @EnvironmentObject var tuning: Tuning
    @State var frame: ShotFrame
    @State private var stock: Stock = .day
    @State private var source: Source = .raw
    @State private var image: UIImage?
    @State private var apple: UIImage?
    @State private var holding = false
    @State private var ms = 0
    @State private var busy = false
    @State private var pending = false
    @State private var note = ""
    @State private var ready = false
    @State private var model = true

    var body: some View {
        VStack(spacing: 0) {
            photo
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    exposureControls
                    ForEach(Knob.groups, id: \.title) { group in
                        if group.applies(stock) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(group.title).font(.light(13)).foregroundStyle(Ink.tertiary)
                                ForEach(group.knobs) { knob in
                                    KnobRow(knob: knob, value: binding(knob), original: Tuning.original(stock.id)[keyPath: knob.path])
                                }
                            }
                        }
                    }
                    actions
                }
                .padding(20)
            }
        }
        .background(Ink.paper.ignoresSafeArea())
        .navigationTitle("Frame \(frame.number)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            stock = tuning.stock(frame.stockID)
            source = frame.rawURL != nil ? .raw : .processed
            ready = true
            develop()
            DevelopEngine.shared.render(frame, stock: stock, source: .apple, longEdge: 1600) { apple = $0?.image }
        }
    }

    // MARK: Parts

    private var photo: some View {
        ZStack {
            Color.black
            if let shown = holding ? (apple ?? image) : image {
                Image(uiImage: shown).resizable().scaledToFit()
            }
            VStack {
                Spacer()
                HStack {
                    Text(holding ? "Apple's photo" : "\(stock.name) · \(source.rawValue)")
                    Spacer()
                    Text(busy ? "Developing…" : "\(ms) ms")
                }
                .font(.light(11)).foregroundStyle(Ink.primary.opacity(0.8))
                .padding(8)
            }
        }
        .frame(maxHeight: 440)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.15, maximumDistance: 40, perform: {}, onPressingChanged: { holding = $0 })
        .accessibilityHint("Hold to see Apple's photo")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 22) {
                ForEach(Tuning.ids, id: \.self) { id in
                    Button {
                        tuning.set(stock)
                        stock = tuning.stock(id)
                        frame.stockID = id
                        library.update(frame)
                        develop()
                    } label: {
                        Text(Tuning.original(id).name + (tuning.isTuned(id) ? "·" : ""))
                            .font(.light(17))
                            .foregroundStyle(stock.id == id ? Ink.primary : Ink.tertiary)
                    }
                }
                Spacer()
            }
            HStack(spacing: 18) {
                ForEach([Source.raw, Source.processed], id: \.self) { s in
                    Button { source = s; develop() } label: {
                        Text(s.rawValue).font(.light(13)).foregroundStyle(source == s ? Ink.primary : Ink.tertiary)
                    }
                    .disabled(s == .raw && frame.rawURL == nil)
                }
                Spacer()
            }
            Text("Hold the photo to see Apple's version.")
                .font(.light(12)).foregroundStyle(Ink.tertiary)
        }
    }

    /// The film's exposure: what the scene's light and the dial did to this frame.
    private var exposureControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Exposure").font(.light(13)).foregroundStyle(Ink.tertiary)
            Text(exposureInfo).font(.light(12)).foregroundStyle(Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("Film exposure").foregroundStyle(Ink.secondary)
                    Spacer()
                    Text(evText(Double(frame.chosenExposure)))
                        .foregroundStyle(frame.chosenExposure == 0 ? Ink.tertiary : Ink.primary)
                        .onTapGesture(count: 2) { setFilmExposure(0) }
                }
                .font(.light(13))
                Slider(value: Binding(get: { Double(frame.chosenExposure) }, set: { setFilmExposure($0) }),
                       in: -2...2, step: 1.0 / 3)
                    .disabled(!model)
            }
            Toggle(isOn: Binding(get: { model }, set: { model = $0; develop() })) {
                Text("Film exposure and low light").font(.light(13)).foregroundStyle(Ink.secondary)
            }
        }
    }

    private var exposureInfo: String {
        let e = DevelopEngine.shared.exposure(frame)
        let shot = "Shot at " + evText(Double(frame.exposureBias)) + ", undone"
        guard model else { return shot + ". Model off: no film exposure, no low light." }
        let r = stock.exposureReport(e)
        var parts = [shot]
        if let ev = r.sceneEV100 { parts.append(String(format: "scene EV %.1f", ev)) }
        parts.append(r.lowLight > 0 ? String(format: "%.2g under from low light", r.lowLight) : "good light")
        parts.append("film " + (r.lowLight > 0 ? signed(r.total) + " EV" : evText(r.total)))
        parts.append("shows " + signed(r.shown) + " EV")
        parts.append(String(format: "grain ×%.2f", r.grain))
        return parts.joined(separator: " · ")
    }

    private func setFilmExposure(_ v: Double) {
        let thirds = Float((v * 3).rounded() / 3)
        guard thirds != frame.chosenExposure || frame.filmExposure == nil else { return }
        frame.filmExposure = thirds
        library.update(frame)
        develop()
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle().fill(Ink.rule).frame(height: 1)
            Button("Save to Photos") {
                note = "Developing at full size…"
                DevelopEngine.shared.saveToPhotos(frame, stock: stock, source: source, model: model) { note = $0 }
            }
            Button("Copy \(stock.name) settings") {
                UIPasteboard.general.string = Tuning.json(stock, pretty: true)
                note = "Copied. Paste them to Claude to put them in the engine."
            }
            ShareLink(items: [frame.rawURL, frame.processedURL].compactMap { $0 }) {
                Text("Share the RAW and Apple's photo")
            }
            Button("Reset \(stock.name) to the engine's version") {
                tuning.reset(stock.id)
                stock = tuning.stock(stock.id)
                develop()
            }
            .foregroundStyle(Ink.secondary)
            if !note.isEmpty { Text(note).font(.light(12)).foregroundStyle(Ink.tertiary) }
        }
        .font(.light(15))
        .foregroundStyle(Ink.primary)
    }

    // MARK: Developing

    private func binding(_ knob: Knob) -> Binding<Double> {
        Binding(
            get: { stock[keyPath: knob.path] },
            set: { v in
                stock[keyPath: knob.path] = v
                tuning.set(stock)
                develop()
            })
    }

    /// Keeps at most one develop running and one waiting, so sliders stay smooth.
    private func develop() {
        guard ready else { return }
        if busy { pending = true; return }
        busy = true
        DevelopEngine.shared.render(frame, stock: stock, source: source, longEdge: 1600, model: model) { result in
            if let result { image = result.image; ms = result.ms }
            busy = false
            if pending { pending = false; develop() }
        }
    }
}

/// One slider: a number in the stock.
struct Knob: Identifiable {
    let id: String
    let label: String
    let path: WritableKeyPath<Stock, Double>
    let range: ClosedRange<Double>
    let format: String

    init(_ label: String, _ path: WritableKeyPath<Stock, Double>, _ range: ClosedRange<Double>, _ format: String = "%.2f") {
        self.id = label
        self.label = label
        self.path = path
        self.range = range
        self.format = format
    }

    struct Group {
        let title: String
        let knobs: [Knob]
        var colourOnly = false
        func applies(_ s: Stock) -> Bool { !(colourOnly && s.monochrome) }
    }

    static let groups: [Group] = [
        Group(title: "Light", knobs: [
            Knob("Exposure (EV)", \.exposure, -2...2),
            Knob("Warmth", \.warmth, -1...1),
            Knob("Tint", \.tint, -1...1),
            Knob("Keep the iPhone's white balance (RAW)", \.rawAdaptation, 0...1),
        ]),
        Group(title: "Colour", knobs: [
            Knob("Saturation", \.saturation, 0...1.6),
            Knob("Print saturation", \.displaySaturation, 0...1.6),
        ], colourOnly: true),
        Group(title: "Tone", knobs: [
            Knob("Shadow contrast", \.curve.toe, 0.4...1.8),
            Knob("Highlight contrast", \.curve.shoulder, 0.3...1.6),
            Knob("Midpoint (stops)", \.curve.pivot, -1...1),
            Knob("Black point", \.curve.black, 0...0.15, "%.3f"),
            Knob("White point", \.curve.white, 0.8...1, "%.3f"),
        ]),
        Group(title: "Light spill", knobs: [
            Knob("Halation", \.halation.strength, 0...1),
            Knob("Halation starts at", \.halation.threshold, 0.3...1),
            Knob("Glow", \.glow.strength, 0...0.6),
            Knob("Glow starts at", \.glow.threshold, 0.3...1),
            Knob("Glow size", \.glow.radius, 0...0.05, "%.3f"),
        ]),
        Group(title: "Texture", knobs: [
            Knob("Grain", \.grain.amount, 0...0.1, "%.3f"),
            Knob("Grain size", \.grain.size, 0.5...4),
            Knob("Grain colour", \.grain.color, 0...1),
            Knob("Softness", \.soften, 0...3),
            Knob("Sharpness", \.sharpen, 0...1.5),
            Knob("Vignette", \.vignette, 0...1),
        ]),
    ]
}

struct KnobRow: View {
    let knob: Knob
    @Binding var value: Double
    let original: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(knob.label).foregroundStyle(Ink.secondary)
                Spacer()
                Text(String(format: knob.format, value))
                    .foregroundStyle(abs(value - original) > 0.0005 ? Ink.primary : Ink.tertiary)
                    .onTapGesture(count: 2) { value = original }
            }
            .font(.light(13))
            Slider(value: $value, in: min(knob.range.lowerBound, value)...max(knob.range.upperBound, value))
        }
    }
}

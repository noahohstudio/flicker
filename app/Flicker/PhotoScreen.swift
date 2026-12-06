import FlickerRoll
import SwiftUI
import UIKit

/// One photo of a developed roll, with the roll's other frames either side: Photo v8 · A, "Straight, Move at 400"
/// (app/SPEC.md, section 7). Back, the stage, the details when open, and four tools: share, turn, details, delete.
struct PhotoScreen: View {
    @EnvironmentObject private var rolls: Rolls
    let rollID: UUID
    @State var index: Int
    let top: CGFloat
    let size: CGSize
    let close: () -> Void

    @State private var detailsOpen = false
    @State private var detailsShown = false
    @State private var dragX: CGFloat = 0
    @State private var dragDown: CGFloat = 0
    @State private var axis: Axis?
    @State private var dragStart = Date()
    @State private var dropped = false
    @State private var deleting = false
    @State private var sharing: URL?
    @State private var ghost: (id: UUID, turn: Int, size: CGSize)?
    @State private var ghostOpacity = 0.0
    @State private var freshOpacity = 1.0
    @State private var name = ""
    @FocusState private var naming: Bool

    private var roll: Roll? { rolls.shelf.rolls.first { $0.id == rollID } }
    private var frames: [FlickerRoll.Frame] { roll.map { rolls.kept($0) } ?? [] }
    private var frame: FlickerRoll.Frame? { frames.indices.contains(index) ? frames[index] : nil }

    private var stageTop: CGFloat { top + 44 }
    private var stageHeight: CGFloat { size.height - 86 - stageTop }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black

            stage
                .scaleEffect(dropped ? 0.8 : 1 - min(dragDown, 400) / 1600,
                             anchor: UnitPoint(x: 0.5, y: (stageTop + stageHeight / 2) / size.height))
                .offset(y: dropped ? size.height : dragDown * 0.7)
                .contentShape(Rectangle())
                .gesture(drag)

            details

            Button { close() } label: {
                Icon.back.line(Ink.two, 1).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to the library")
            .at(10, top)

            toolBar

            if deleting, let frame, let roll { deleteSheet(frame, roll) }
        }
        .frame(width: size.width, height: size.height)
        .ignoresSafeArea(.keyboard)
        .sheet(item: $sharing) { url in ShareSheet(items: [url]).presentationDetents([.medium, .large]) }
        .onAppear { name = frame.flatMap { rolls.note($0.id).name } ?? "" }
        .onChange(of: index) { _, _ in
            naming = false
            name = frame.flatMap { rolls.note($0.id).name } ?? ""
            findPlace()
        }
    }

    // MARK: The stage

    private func aspect(_ f: FlickerRoll.Frame) -> CGFloat { Aspects.of(f.developedFile, turn: rolls.note(f.id).turn) }

    private func closedSize(_ a: CGFloat) -> CGSize {
        let cap = min(660, stageHeight - 30)
        let w = size.width - 2 * Space.s2
        let h = (w / a).rounded()
        return h > cap ? CGSize(width: (cap * a).rounded(), height: cap) : CGSize(width: w, height: h)
    }

    private func openSize(_ a: CGFloat) -> CGSize {
        let w = 330 * sqrt(min(1, a)), h = w / a
        return h > 376 ? CGSize(width: 376 * a, height: 376) : CGSize(width: w, height: h)
    }

    /// Each frame's rectangle: the current one centred, the others either side, 8 between.
    private var rects: [CGRect] {
        let sizes = frames.map { detailsOpen ? openSize(aspect($0)) : closedSize(aspect($0)) }
        guard !sizes.isEmpty, sizes.indices.contains(index) else { return [] }
        let midY = detailsOpen ? stageTop + 200 : stageTop + stageHeight / 2
        var centres = [CGFloat](repeating: 0, count: sizes.count)
        centres[index] = size.width / 2 + dragX
        for i in stride(from: index + 1, to: sizes.count, by: 1) {
            centres[i] = centres[i - 1] + sizes[i - 1].width / 2 + Space.s2 + sizes[i].width / 2
        }
        for i in stride(from: index - 1, through: 0, by: -1) {
            centres[i] = centres[i + 1] - sizes[i + 1].width / 2 - Space.s2 - sizes[i].width / 2
        }
        return sizes.indices.map { i in
            CGRect(x: centres[i] - sizes[i].width / 2, y: midY - sizes[i].height / 2, width: sizes[i].width, height: sizes[i].height)
        }
    }

    private var stage: some View {
        let r = rects
        return ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(Array(frames.enumerated()), id: \.element.id) { i, f in
                if r.indices.contains(i), r[i].maxX > -size.width, r[i].minX < size.width * 2 {
                    ZStack {
                        Tile(file: f.developedFile, turn: rolls.note(f.id).turn, longEdge: 1600)
                            .opacity(i == index ? freshOpacity : 1)
                        if let ghost, ghost.id == f.id, i == index {
                            Tile(file: f.developedFile, turn: ghost.turn, longEdge: 1600, ground: false)
                                .frame(width: ghost.size.width, height: ghost.size.height)
                                .opacity(ghostOpacity)
                        }
                    }
                    .frame(width: r[i].width, height: r[i].height)
                    .offset(x: r[i].minX, y: r[i].minY)
                    .accessibilityLabel(rolls.note(f.id).name ?? "Frame \(f.number)")
                }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { g in
                let dx = g.translation.width, dy = g.translation.height
                if axis == nil { axis = abs(dx) > abs(dy) ? .horizontal : .vertical; dragStart = Date() }
                if axis == .horizontal {
                    let atEnd = (index == 0 && dx > 0) || (index == frames.count - 1 && dx < 0)
                    dragX = atEnd ? dx * 0.3 : dx
                } else if !detailsOpen {
                    dragDown = max(0, dy)
                }
            }
            .onEnded { g in
                let dx = g.translation.width, dy = g.translation.height
                let quick = Date().timeIntervalSince(dragStart) < 0.25
                if axis == .horizontal {
                    withAnimation(Ease.move()) {
                        if (dx < -60 || (quick && dx < -20)) && index < frames.count - 1 { index += 1 }
                        else if (dx > 60 || (quick && dx > 20)) && index > 0 { index -= 1 }
                        dragX = 0
                    }
                } else if axis == .vertical {
                    if dy < -60 && !detailsOpen { setDetails(true) }
                    else if dy > 60 && detailsOpen { setDetails(false) }
                    else if dy > 90 && !detailsOpen {
                        withAnimation(Ease.move()) { dropped = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.42) { close() }
                    } else {
                        withAnimation(Ease.move()) { dragDown = 0 }
                    }
                }
                axis = nil
            }
    }

    // MARK: The details (7.2)

    private func setDetails(_ open: Bool) {
        naming = false
        withAnimation(Ease.move()) { detailsOpen = open; dragDown = 0 }
        if open {
            findPlace()
            detailsShown = true
        } else {
            detailsShown = false
        }
    }

    @ViewBuilder private var details: some View {
        if let frame, let roll {
            let note = rolls.note(frame.id)
            let y = stageTop + 402
            ZStack(alignment: .topLeading) {
                TextField("", text: $name, prompt: Text("Frame \(frame.number)").foregroundStyle(Ink.three))
                    .font(Garamond.font(Size.body))
                    .foregroundStyle(Ink.one)
                    .tint(Ink.one)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.sentences)
                    .submitLabel(.done)
                    .focused($naming)
                    .onSubmit { naming = false }
                    .onChange(of: name) { _, new in
                        if new.count > 60 { name = String(new.prefix(60)) }
                        rolls.rename(frame.id, name)
                    }
                    .frame(width: size.width - 2 * Space.s4, height: 32.2, alignment: .leading)
                    .at(Space.s4, 0)
                Ink.rule.frame(width: size.width - 2 * Space.s4, height: 1).at(Space.s4, 32.2)

                let facts: [(String, String, Bool)] = [
                    ("Taken", Words.taken(frame.capturedAt), true),
                    ("Place", note.place ?? (note.latitude == nil ? "Location was off" : ""), note.place != nil || note.latitude != nil),
                    ("Film", Film.named(roll.stockID).name, true),
                    ("Frame", "\(frame.number) of \(roll.frames.count)", true),
                    ("Developed", Words.developed(roll.developsAt), true),
                    ("Photos", rolls.isSaved(frame.id) ? "Saved to your camera roll" : "Not in your camera roll", true),
                ]
                ForEach(Array(facts.enumerated()), id: \.offset) { i, fact in
                    let baseline = 45.2 + CGFloat(i) * 26.25 + 18
                    Text(fact.0).type(Size.small, Ink.three).at(baseline: baseline, x: Space.s4, size: Size.small)
                    Text(fact.1).type(Size.small, fact.2 ? Ink.one : Ink.three).lineLimit(1)
                        .at(baseline: baseline, x: 116, size: Size.small)
                }
            }
            .frame(width: size.width, height: 210, alignment: .topLeading)
            .offset(y: y + (detailsShown ? 0 : 28))
            .opacity(detailsShown ? 1 : 0)
            .animation(detailsShown ? Ease.move(Ease.slide).delay(Ease.slide * 0.75) : Ease.move(Ease.quick), value: detailsShown)
            .allowsHitTesting(detailsOpen)
            .accessibilityHidden(!detailsOpen)
        }
    }

    /// The place name for the open frame, asked of Apple's maps service once and kept with the frame.
    private func findPlace() {
        guard detailsOpen, let frame else { return }
        let note = rolls.note(frame.id)
        guard note.place == nil, let lat = note.latitude, let lon = note.longitude else { return }
        Task {
            if let place = await Places.shared.name(latitude: lat, longitude: lon) { rolls.setPlace(frame.id, place) }
        }
    }

    // MARK: The tool bar

    private var toolBar: some View {
        let step = (size.width - 28) / 4
        return ZStack(alignment: .topLeading) {
            tool(Icon.share, "Share", at: 14 + step * 0.5) { share() }
            tool(Icon.turn, "Rotate 90 degrees", at: 14 + step * 1.5) { turn() }
            tool(Icon.details, "Details", at: 14 + step * 2.5, lit: detailsOpen) { setDetails(!detailsOpen) }
            tool(Icon.delete, "Delete", at: 14 + step * 3.5) { naming = false; deleting = true }
        }
        .frame(width: size.width, height: 52, alignment: .topLeading)
        .offset(y: size.height - 86)
    }

    private func tool(_ icon: Icon, _ label: String, at x: CGFloat, lit: Bool = false, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon.line(lit ? Ink.one : Ink.two, 1.2)
                .animation(.linear(duration: Ease.quick), value: lit)
                .frame(width: 24, height: 24)
                .frame(width: 52, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .at(x - 26, 2)
    }

    /// Turns the frame a quarter turn clockwise. Not an animation (Noah, December 3: "i like that the rotate isn't an
    /// animation"): a faint copy of the old frame fades off while the new one comes up from 0.85.
    private func turn() {
        guard let frame else { return }
        let before = rects.indices.contains(index) ? rects[index].size : .zero
        ghost = (frame.id, rolls.note(frame.id).turn, before)
        ghostOpacity = 0.15
        freshOpacity = 0.85
        rolls.turn(frame.id)
        withAnimation(.linear(duration: Ease.quick)) { ghostOpacity = 0; freshOpacity = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + Ease.quick) { ghost = nil }
    }

    /// Shares the developed photo, turned as it's shown, named as it's named.
    private func share() {
        guard let frame, let url = Files.photo(frame.developedFile) else { return }
        let title = rolls.note(frame.id).name ?? "Frame \(frame.number)"
        let safe = title.replacingOccurrences(of: "/", with: " ").trimmingCharacters(in: .whitespaces)
        let out = URL.temporaryDirectory.appending(path: (safe.isEmpty ? "Frame \(frame.number)" : safe) + ".jpg")
        let turn = rolls.note(frame.id).turn
        try? FileManager.default.removeItem(at: out)
        if turn == 0 {
            try? FileManager.default.copyItem(at: url, to: out)
        } else if let image = UIImage(contentsOfFile: url.path) {
            let turned = image.turned(quarterTurns: turn)
            if let data = turned.jpegData(compressionQuality: 0.93) { try? data.write(to: out) }
        }
        sharing = FileManager.default.fileExists(atPath: out.path) ? out : url
    }

    // MARK: Delete (7.4)

    private func deleteSheet(_ frame: FlickerRoll.Frame, _ roll: Roll) -> some View {
        let film = Film.named(roll.stockID).name
        // Noah, December 6: "Delete from Flecker only". The copy in the camera roll stays, so the words say so. These
        // words are a stand-in until they're settled on the desk.
        let words = rolls.isSaved(frame.id)
            ? "It leaves your \(film) roll for good. The copy in your camera roll stays."
            : "It leaves your \(film) roll for good. It can’t be brought back."
        return ZStack(alignment: .bottom) {
            Color.black.opacity(0.6).contentShape(Rectangle()).onTapGesture { deleting = false }
            VStack(alignment: .leading, spacing: 0) {
                Text("Delete frame \(frame.number)?").type(Size.body)
                Text(words).type(Size.small, Ink.two).fixedSize(horizontal: false, vertical: true).padding(.top, Space.s1)
                sheetButton("Delete", Color(red: 0xe0 / 255, green: 0xa3 / 255, blue: 0x9a / 255)) {
                    rolls.delete(frame)
                    deleting = false
                    close()
                }
                .padding(.top, 22)
                sheetButton("Keep it", Ink.one) { deleting = false }.padding(.top, 10)
            }
            .padding(.top, 26)
            .padding(.horizontal, Space.s4)
            .padding(.bottom, 48)
            .frame(width: size.width, alignment: .leading)
            .background(Color(red: 0x0c / 255, green: 0x0c / 255, blue: 0x0b / 255))
            .overlay(alignment: .top) { Ink.rule.frame(height: 1) }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Delete this photo")
        }
        .frame(width: size.width, height: size.height)
    }

    private func sheetButton(_ word: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(word).type(Size.body, color)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Capsule().fill(Ink.wash))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}

/// The system share sheet.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

extension UIImage {
    /// The image turned clockwise by quarter turns, drawn upright.
    func turned(quarterTurns: Int) -> UIImage {
        let q = ((quarterTurns % 4) + 4) % 4
        guard q != 0 else { return self }
        let out = q % 2 == 1 ? CGSize(width: size.height, height: size.width) : size
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: out, format: format).image { ctx in
            let c = ctx.cgContext
            c.translateBy(x: out.width / 2, y: out.height / 2)
            c.rotate(by: CGFloat(q) * .pi / 2)
            draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        }
    }
}

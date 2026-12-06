import AVKit
import FlickerRoll
import SwiftUI

/// Where things sit on the camera. Drawn at 402 by 874 (app/SPEC.md, section 4); on iPhone 17 this lands on the
/// prototype exactly. On other phones the top is measured from the status bar and the deck and film word from the
/// bottom; the viewfinder stays 3 by 4 and, on a short phone, gets smaller rather than cropping the frame.
struct CameraLayout {
    let width: CGFloat
    let height: CGFloat
    let viewfinder: CGRect

    init(size: CGSize, safeTop: CGFloat) {
        width = size.width
        height = size.height
        let top = safeTop + 30
        let tallest = (size.height - 134 - 112) - top
        let h = min(size.width * 4 / 3, tallest)
        let w = h * 3 / 4
        viewfinder = CGRect(x: (size.width - w) / 2, y: top, width: w, height: h)
    }

    var deckCentre: CGFloat { height - 134 }
    var filmBaseline: CGFloat { height - 50.1 }
    var edgeBaseline: CGFloat { viewfinder.maxY + 29.5 }
}

/// The camera: Camera v10 with the two-roll counter, Two rolls v1 · B (Noah, December 5: "B, faint"). Nothing else is
/// on it: the edge print, the library, the shutter, the frames left and the film.
struct CameraScreen: View {
    @EnvironmentObject private var rolls: Rolls
    @EnvironmentObject private var camera: Camera
    let layout: CameraLayout
    /// On screen, not under the library.
    let front: Bool
    let openLibrary: () -> Void

    /// Shots pressed but not yet written, so the counter answers at once.
    @State private var pending = 0
    /// The 620 ms after a roll's twelfth frame, before the next roll comes in (SPEC 4.6).
    @State private var heldFilm: Film?
    @State private var counterHeld: String?
    @State private var counterFaded = false
    @State private var blink = false
    @State private var press = false
    @State private var sheetOpen = false
    @State private var chipOpen = false
    @State private var chipToken = 0

    private enum Shown: Equatable {
        case choose
        case loaded(Film, locked: Bool, left: Int)
        case out(Film?)
    }

    private var shown: Shown {
        if let film = heldFilm { return .loaded(film, locked: true, left: 0) }
        switch rolls.camera {
        case .chooseFilm: return .choose
        case .outOfFilm: return .out(rolls.lastFilm)
        case .shooting(let roll):
            let film = Film.named(roll.stockID)
            let left = roll.framesLeft - pending
            if left > 0 { return .loaded(film, locked: !roll.frames.isEmpty || pending > 0, left: left) }
            return rolls.freeRollsLeft > 0 ? .choose : .out(film)
        }
    }

    private var isOut: Bool { if case .out = shown { return true } else { return false } }
    private var locked: Bool { if case .choose = shown { return false } else if case .loaded(_, let l, _) = shown { return l } else { return true } }
    private var discScale: CGFloat { shown == .choose ? 0 : 1 }

    private var framesLeft: Int {
        switch shown {
        case .choose: return 12
        case .loaded(_, _, let left): return left
        case .out: return 0
        }
    }

    private var filmWord: String {
        switch shown {
        case .choose: return "Choose your film"
        case .loaded(let film, _, _): return "\(film.name) film"
        case .out(let film): return film.map { "\($0.name) film" } ?? ""
        }
    }

    /// The counter's dots: a roll's dot turns used the moment its twelfth frame is taken.
    private var dots: [Bool] {
        var d = rolls.dots
        if case .shooting(let roll) = rolls.camera, roll.framesLeft - pending <= 0, let i = d.firstIndex(of: false) { d[i] = true }
        return d
    }

    private var chipWords: (String, String) {
        Words.chip(framesLeft: framesLeft, rollsAfter: rolls.rollsAfter, outOfFilm: isOut, rollsThisWeek: dots.count)
    }

    var body: some View {
        let vf = layout.viewfinder
        ZStack(alignment: .topLeading) {
            Color.black.contentShape(Rectangle()).onTapGesture { closeChip() }

            viewfinder.frame(width: vf.width, height: vf.height).clipped().at(vf.minX, vf.minY)

            Text("Develops Monday at 8 am").type(Size.small, Ink.three)
                .at(baseline: layout.edgeBaseline, x: 20, size: Size.small)
                .internalControls()

            libraryButton
            shutter.at(layout.width / 2 - 39, layout.deckCentre - 39)
            counter
            filmButton

            chip.allowsHitTesting(false)
            filmSheet
        }
        .frame(width: layout.width, height: layout.height)
        .gesture(DragGesture(minimumDistance: 24).onEnded { g in
            let dx = g.translation.width, dy = g.translation.height
            if !sheetOpen && dx < -90 && abs(dy) < abs(dx) { closeChip(); openLibrary() }
        })
        .onCameraCaptureEvent(isEnabled: front && !sheetOpen && !isOut) { event in
            if event.phase == .ended { shutterPressed() }
        }
    }

    // MARK: The viewfinder

    @ViewBuilder private var viewfinder: some View {
        let vf = layout.viewfinder
        ZStack(alignment: .topLeading) {
            Viewfinder(session: camera.session) { _ in closeChip() }
            if camera.status == .denied { cameraOff }
            if blink { Color.black }
            // Out of film (Out of film v2): the scene dims and blurs under the words.
            ZStack {
                Rectangle().fill(.thinMaterial)
                Color.black.opacity(0.8)
            }
            .opacity(isOut ? 1 : 0)
            .animation(Ease.fade().delay(0.12), value: isOut)
            .allowsHitTesting(false)

            Text("That’s the roll.").type(Size.large)
                .at(baseline: vf.height / 2 + 9.4, x: 20, size: Size.large)
                .opacity(isOut ? 1 : 0)
                .animation(Ease.fade().delay(0.12), value: isOut)
                .accessibilityHidden(!isOut)
        }
        .environment(\.colorScheme, .dark)
    }

    /// Stand-in until worded on the desk: what the viewfinder says when camera access is off.
    private var cameraOff: some View {
        let vf = layout.viewfinder
        return ZStack(alignment: .topLeading) {
            Color.black
            Text("Flecker can’t use the camera.").type(Size.body)
                .at(baseline: vf.height / 2 - 4, x: 20, size: Size.body)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
            } label: {
                Text("Turn it on in Settings").type(Size.body, Ink.two).frame(height: 44)
            }
            .at(20, vf.height / 2 + 4)
        }
    }

    // MARK: The deck

    private var libraryButton: some View {
        Button { closeChip(); openLibrary() } label: {
            Icon.library.line(Ink.two, 1.3)
                .frame(width: 31, height: 26)
                .padding(.leading, 2)
                .frame(width: 96, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Library")
        .at(20, layout.deckCentre - 22)
    }

    private var shutter: some View {
        Button { shutterPressed() } label: {
            ZStack {
                Circle().strokeBorder(Color(red: 214 / 255, green: 210 / 255, blue: 203 / 255).opacity(0.62), lineWidth: 1.5)
                Circle().fill(Ink.one).frame(width: 63, height: 63)
                    .scaleEffect(press ? 0.9 : 1)
                    .animation(Ease.move(Ease.quick), value: press)
                    .scaleEffect(discScale)
                    .animation(discScale == 0 ? Ease.move(Ease.quick) : Ease.move(Ease.slide).delay(Ease.quick), value: discScale)
            }
            .frame(width: 78, height: 78)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .opacity(isOut ? 0.3 : 1)
        .animation(Ease.fade(), value: isOut)
        .allowsHitTesting(!isOut)
        .accessibilityLabel(shown == .choose ? "Choose your film" : "Take a photo")
    }

    private var counter: some View {
        Button { toggleChip() } label: {
            Text(counterHeld ?? "\(framesLeft)").type(Size.large).tracking(-0.28)
                .contentTransition(.identity)
                .opacity(counterFaded ? 0 : 1)
                .animation(.linear(duration: Ease.quick), value: counterFaded)
                .overlay(alignment: .top) {
                    // 6 apart, as Play draws them (counter.html).
                    HStack(spacing: 6) {
                        ForEach(Array(dots.enumerated()), id: \.offset) { _, used in
                            Circle().fill(used ? Color(red: 0x3a / 255, green: 0x38 / 255, blue: 0x34 / 255) : Ink.one)
                                .frame(width: 5, height: 5)
                                .animation(Ease.fade(), value: used)
                        }
                    }
                    .fixedSize()
                    .offset(y: Garamond.ascent(Size.large) + 9.7)
                }
                .frame(width: 96, height: 44, alignment: .topTrailing)
                .padding(.top, 0)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(chipWords.0), \(chipWords.1.prefix(1).lowercased() + chipWords.1.dropFirst())")
        // The number's baseline sits 8.4 below the deck's centre, its right edge 20 from the screen's.
        .offset(x: layout.width - 20 - 96, y: layout.deckCentre + 8.4 - Garamond.ascent(Size.large))
    }

    private var filmButton: some View {
        ZStack(alignment: .topLeading) {
            HStack(spacing: 0) {
                Text(filmWord).type(Size.body).contentTransition(.identity)
                Icon.chevronUp.line(Ink.three, 1.3)
                    .frame(width: 12, height: 8)
                    .animation(Ease.fade()) { $0.opacity(locked ? 0 : 1) }
                    .frame(width: locked ? 0 : 12, alignment: .leading)
                    .clipped()
                    .padding(.leading, locked ? 0 : Space.s2)
            }
            .animation(Ease.move(), value: locked)
            .at(baseline: layout.filmBaseline, x: layout.width / 2, size: Size.body, .center)

            Color.clear
                .frame(width: layout.width, height: 44)
                .contentShape(Rectangle())
                .onTapGesture { if !locked { closeChip(); openSheet() } }
                .accessibilityElement()
                .accessibilityLabel("This week’s film")
                .accessibilityValue(filmWord)
                .accessibilityAddTraits(locked ? [] : .isButton)
                .at(0, layout.filmBaseline - 27.9)
        }
    }

    // MARK: The chip (Two rolls v1 · B)

    private var chip: some View {
        let (one, two) = chipWords
        let vf = layout.viewfinder
        return VStack(alignment: .trailing, spacing: 0) {
            Text(one).type(Size.small).frame(height: 19.5)
            Text(two).type(Size.small, Color(red: 0xb3 / 255, green: 0xaf / 255, blue: 0xa8 / 255)).frame(height: 19.5)
        }
        .fixedSize()
        .padding(.vertical, Space.s2)
        .padding(.horizontal, Space.s3)
        .background {
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Color.black.opacity(0.35)
            }
            .environment(\.colorScheme, .dark)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .animation(.linear(duration: Ease.quick)) { $0.opacity(chipOpen ? 1 : 0) }
        .animation(Ease.move(Ease.quick)) { $0.offset(y: chipOpen ? 0 : 4) }
        .frame(width: vf.maxX - 12, height: vf.maxY - 12, alignment: .bottomTrailing)
    }

    private func toggleChip() {
        if chipOpen { closeChip(); return }
        chipOpen = true
        chipToken += 1
        let token = chipToken
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { if chipToken == token { chipOpen = false } }
    }

    private func closeChip() { if chipOpen { chipOpen = false; chipToken += 1 } }

    // MARK: The film sheet (from Camera v7)

    private var chosenFilm: Film? { rolls.current.map { Film.named($0.stockID) } }

    private var filmSheet: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.6)
                .contentShape(Rectangle())
                .onTapGesture { closeSheet() }
                .opacity(sheetOpen ? 1 : 0)
                .animation(.linear(duration: Ease.slide), value: sheetOpen)

            VStack(spacing: 0) {
                Color.clear.frame(height: 1 + Space.s3)
                ForEach(Array(Film.all.enumerated()), id: \.element.id) { i, film in
                    Button { pick(film) } label: {
                        HStack(alignment: .firstTextBaseline) {
                            Text(film.name).type(Size.body, film == chosenFilm ? Ink.one : Ink.two)
                            Spacer(minLength: Space.s3)
                            Text(film.line).type(Size.small, Ink.three)
                        }
                        .padding(.top, 30.5 - Garamond.ascent(Size.body))
                        .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .topLeading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(Still())
                    .overlay(alignment: .bottom) { if i < Film.all.count - 1 { Ink.rule.frame(height: 1) } }
                }
                Color.clear.frame(height: 48)
            }
            .padding(.horizontal, Space.s4)
            .background(Color(red: 0x0c / 255, green: 0x0c / 255, blue: 0x0b / 255))
            .overlay(alignment: .top) { Ink.rule.frame(height: 1) }
            // Only the sheet moves: the rows change at once and fall with it, all together (Noah, December 6: "Let
            // them all fall equally when a decision has been made").
            .animation(Ease.move()) { $0.offset(y: sheetOpen ? 0 : 260) }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Choose this week’s film")
        }
        .frame(width: layout.width, height: layout.height)
        .allowsHitTesting(sheetOpen)
        .accessibilityHidden(!sheetOpen)
    }

    private func openSheet() { sheetOpen = true }
    private func closeSheet() { sheetOpen = false }

    private func pick(_ film: Film) {
        rolls.choose(film)
        closeSheet()
    }

    // MARK: Taking a photo

    private func shutterPressed() {
        closeChip()
        switch shown {
        case .choose:
            openSheet()
        case .out:
            return
        case .loaded(let film, _, let left):
            guard left > 0, camera.status == .ready else {
                InternalLog.note("shutter: not taken, \(left) left, camera \(camera.status)")
                return
            }
            let number = 12 - left + 1
            let lastOfRoll = left == 1
            let rollsToCome = rolls.freeRollsLeft > 0

            blink = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { blink = false }
            press = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { press = false }

            pending += 1
            if lastOfRoll && rollsToCome { nextRollComesIn(after: film) }

            let place = Places.shared.now
            InternalLog.note("shutter: frame \(number) of \(film.id)")
            camera.shoot(number: number) { shot in
                InternalLog.note(shot == nil ? "capture: frame \(number) came back empty" : "capture: frame \(number) written")
                if var shot {
                    shot.location = place ?? Places.shared.now
                    rolls.expose(shot)
                }
                pending -= 1
                // Location is asked once, at the first frame (Noah, December 6: "Ask at the first frame").
                Places.shared.askAtFirstFrame()
            }
        }
    }

    /// After roll 1's twelfth frame: at 620 ms the counter fades out, the shutter empties and the film word asks again;
    /// at 820 ms the counter comes back at 12 (SPEC 4.6).
    private func nextRollComesIn(after film: Film) {
        heldFilm = film
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.62) {
            counterHeld = "0"
            counterFaded = true
            heldFilm = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + Ease.quick) {
                counterHeld = nil
                counterFaded = false
            }
        }
    }
}

/// A button that doesn't dim while pressed, so a row on the film sheet looks like the others as the sheet falls.
private struct Still: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

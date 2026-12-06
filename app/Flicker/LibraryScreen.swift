import FlickerRoll
import SwiftUI

/// The library: Library v10 · C, "Rubber band" (app/SPEC.md, section 5), with the reveal (Reveal v11, section 6)
/// playing inside it on Monday. A vertical scroll on black: the way back to the camera, the title and the film filter,
/// this week's section, then every roll that has arrived, newest first.
struct LibraryScreen: View {
    @EnvironmentObject private var rolls: Rolls
    /// Where the page starts under the status bar: the prototype's 54.
    let top: CGFloat
    let size: CGSize
    let toCamera: () -> Void
    /// Says when the library starts or stops being pulled or swiped, so the camera can wake underneath.
    let peek: (Bool) -> Void
    let openPhoto: (Roll, Int) -> Void

    @State private var filter: Film?
    @State private var filterOpen = false
    @State private var settingsOpen = false

    // The pull back to the camera (5.6): how far the library has come down, and how much of it is left to see.
    @State private var pulling = false
    @State private var shift: CGFloat = 0
    @State private var shown = 1.0
    // The swipe right (5.6).
    @State private var swipeX: CGFloat = 0
    @State private var swiping = false

    // This week's section opening in (5.4).
    @State private var weekHeight: CGFloat?
    @State private var weekWords = 1.0
    @State private var weekRules = 1.0

    // The reveal (section 6).
    @State private var revealing: Roll?
    @State private var revealStep = RevealStep.developing
    @State private var revealHeight: CGFloat = 96.2
    @State private var revealWords = 1.0
    @State private var revealHeading = 0.0
    @State private var photosIn = 0
    /// Rolls opened in this visit that wait for the next one to show as ordinary rolls (3.4).
    @State private var heldBack: Set<UUID> = []

    private enum RevealStep { case developing, roll, done }

    private var rowWidth: CGFloat { size.width - 2 * Space.s2 }

    var body: some View {
        ScrollView(.vertical) {
            page
                .frame(width: size.width, alignment: .topLeading)
                .frame(minHeight: size.height, alignment: .top)
                .background(PullHook(canPull: canPull, moved: pullMoved, ended: pullEnded))
        }
        .scrollIndicators(.hidden)
        .scrollDisabled(swiping)
        .background(Color.black)
        .opacity(shown)
        .offset(x: swipeX, y: shift)
        .simultaneousGesture(swipeRight)
        .task(id: revealKey) { await reveal() }
        .onChange(of: pulling || swiping) { _, on in peek(on) }
        .onAppear(perform: openWeekIfNew)
        .overlay(alignment: .topLeading) { SettingsSheet(open: $settingsOpen, top: top, size: size) }
    }

    // MARK: The page

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: top)
            topBar
            titleRow
            weekSlot
            revealSlot
            ForEach(pastRolls) { roll in rollBlock(roll) }
            Color.clear.frame(height: 64)
        }
        .overlay(alignment: .topLeading) { filterMenu }
    }

    /// The way back to the camera in the middle, and settings behind three dots at the right (Library v4 · A): a grid
    /// of three, 20 above and below, 10 from each side.
    private var topBar: some View {
        ZStack(alignment: .topLeading) {
            Button { leave() } label: {
                Icon.camera.line(Ink.two, 1.15)
                    .frame(width: 25, height: 20)
                    .frame(width: 46, height: 46)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to the camera")
            .frame(width: size.width, height: 86)

            Button { settingsOpen = true } label: {
                Dots().fill(Ink.three)
                    .frame(width: 20, height: 4)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
            .at(size.width - Space.s4 + 10 - 44, Space.s4 + 1)
        }
        .frame(width: size.width, height: 86, alignment: .topLeading)
    }

    private var titleRow: some View {
        ZStack(alignment: .topLeading) {
            Text("Library").type(Size.large).tracking(-0.14)
                .at(baseline: 31.4, x: Space.s4, size: Size.large)
            if let filter {
                Text(filter.name).type(Size.small, Ink.two)
                    .frame(width: size.width - 60, height: 44, alignment: .trailing)
            }
            Button { withAnimation(.linear(duration: Ease.quick)) { filterOpen.toggle() } } label: {
                Icon.filter.line(filter == nil ? Ink.two : Ink.one, 1.2)
                    .frame(width: 20, height: 14)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Show one film")
            .at(size.width - 52, 0)
        }
        .frame(width: size.width, height: 44, alignment: .topLeading)
    }

    @ViewBuilder private var filterMenu: some View {
        if filterOpen {
            ZStack(alignment: .topLeading) {
                Color.clear.contentShape(Rectangle())
                    .onTapGesture { withAnimation(.linear(duration: Ease.quick)) { filterOpen = false } }
                VStack(alignment: .leading, spacing: 0) {
                    filterItem("All", picked: filter == nil) { filter = nil }
                    ForEach(Film.all) { film in filterItem(film.name, picked: filter == film) { filter = film } }
                }
                .padding(.vertical, Space.s1)
                .frame(width: 160, alignment: .leading)
                .background(Color(red: 0x0c / 255, green: 0x0c / 255, blue: 0x0b / 255))
                .overlay(Rectangle().strokeBorder(Ink.rule, lineWidth: 1))
                .at(size.width - 172, top + 132)
            }
            .transition(.opacity)
        }
    }

    private func filterItem(_ word: String, picked: Bool, pick: @escaping () -> Void) -> some View {
        Button {
            pick()
            withAnimation(.linear(duration: Ease.quick)) { filterOpen = false }
        } label: {
            Text(word).type(Size.body, picked ? Ink.one : Ink.two)
                .padding(.leading, Space.s4)
                .frame(width: 160, height: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: This week's section (5.2)

    private struct Week { let film: String; let left: String; let line: String }

    /// What this week's section says, or nil when there's no section.
    private var week: Week? {
        let thisWeek = rolls.thisWeek
        guard rolls.takenThisWeek > 0 else { return nil }
        let line = Words.countdown(from: rolls.now, to: rolls.nextLabDay)
        switch rolls.camera {
        case .shooting(let roll):
            return Week(film: Film.named(roll.stockID).name, left: "\(roll.framesLeft) of 12 left", line: line)
        case .chooseFilm:
            // Between rolls: not designed yet; the camera's own words stand in.
            return Week(film: "Choose your film", left: "12 of 12 left", line: line)
        case .outOfFilm:
            return Week(film: rolls.lastFilm?.name ?? "", left: "All \(12 * thisWeek.count) taken", line: line)
        }
    }

    @ViewBuilder private var weekSlot: some View {
        // Shown when there's a week and no reveal is waiting to start or still playing.
        if let week, rolls.pending.isEmpty || revealStep == .done {
            let full: CGFloat = 20 + 96.2
            VStack(spacing: 0) {
                Color.clear.frame(height: 20)
                section(film: week.film, left: week.left, line: week.line, words: weekWords, rules: weekRules)
            }
            .frame(height: weekHeight ?? full, alignment: .top)
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { leave() }
        }
    }

    /// The section: two Rules, the film and frames left, the countdown. 96.2 tall.
    private func section(film: String, left: String, line: String, words: Double, rules: Double) -> some View {
        ZStack(alignment: .topLeading) {
            Ink.rule.frame(width: size.width, height: 1).opacity(rules)
            Group {
                Text(film).type(Size.body).at(baseline: 39.5, x: Space.s4, size: Size.body)
                Text(left).type(Size.body, Ink.two).at(baseline: 39.5, x: size.width - Space.s4, size: Size.body, .trailing)
                Text(line).type(Size.small, Ink.two).at(baseline: 69.7, x: Space.s4, size: Size.small)
            }
            .opacity(words)
            Ink.rule.frame(width: size.width, height: 1).opacity(rules).at(0, 95.2)
        }
        .frame(width: size.width, height: 96.2, alignment: .topLeading)
    }

    /// The first time the library opens after the week's first frame, the section opens in (5.4). Marked seen at once.
    private func openWeekIfNew() {
        guard rolls.pending.isEmpty, week != nil, !rolls.weekSectionSeen else { return }
        openWeek(after: 0.3)
    }

    private func openWeek(after delay: Double) {
        rolls.markWeekSectionSeen()
        weekHeight = 0; weekWords = 0; weekRules = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(Ease.move(Ease.open)) { weekHeight = 20 + 96.2 }
            withAnimation(Ease.fade().delay(Ease.open * 0.6)) { weekWords = 1 }
            withAnimation(Ease.fade().delay(Ease.open)) { weekRules = 1 }
        }
    }

    // MARK: The reveal (section 6)

    /// The roll the reveal plays: the newest that has arrived and isn't open, once every frame waiting has developed.
    private var revealKey: UUID? { rolls.readyToReveal ? rolls.pending.first?.id : nil }

    @ViewBuilder private var revealSlot: some View {
        if let roll = revealing ?? rolls.pending.first {
            let frames = rolls.kept(roll)
            let rowsHeight = Justify.height(rows(for: frames))
            VStack(spacing: 0) {
                Color.clear.frame(height: 20)
                ZStack(alignment: .topLeading) {
                    if revealStep == .developing {
                        section(film: Film.named(roll.stockID).name,
                                left: roll.framesLeft == 0 ? "All 12 taken" : "\(roll.framesLeft) of 12 left",
                                line: "Developing", words: revealWords, rules: revealWords)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            Color.clear.frame(height: 21)
                            heading(roll).opacity(revealHeading)
                            Color.clear.frame(height: Space.s2)
                            photos(roll, frames: frames, ground: false) { i in i < photosIn }
                        }
                        .frame(height: 21 + 25.2 + Space.s2 + rowsHeight + 1, alignment: .top)
                    }
                }
                .frame(width: size.width, height: revealStep == .developing ? 96.2 : revealHeight, alignment: .topLeading)
                .clipped()
            }
        }
    }

    private func reveal() async {
        guard revealing == nil, let roll = rolls.pending.first, rolls.readyToReveal else { return }
        revealing = roll
        heldBack = Set(rolls.pending.map(\.id)).subtracting([roll.id])
        let frames = rolls.kept(roll)
        // Decode the photos beforehand, so they're ready to fade in.
        var ready = 0
        for f in frames { if let file = f.developedFile { Darkroom.shared.thumbnail(file) { _ in ready += 1 } } }

        guard await pause(1.2) else { return }
        withAnimation(Ease.fade()) { revealWords = 0 }
        guard await pause(0.6) else { return }

        let rollHeight = 25.2 + Space.s2 + Justify.height(rows(for: frames))
        revealStep = .roll
        revealHeight = 96.2
        withAnimation(Ease.move(Ease.open)) { revealHeight = rollHeight + 22 }
        withAnimation(.linear(duration: Ease.open / 2)) { revealHeading = 1 }
        guard await pause(Ease.open) else { return }

        var waited = 0.0
        while ready < frames.count && waited < 4 { guard await pause(0.1) else { return }; waited += 0.1 }
        for i in frames.indices {
            withAnimation(Ease.fade()) { photosIn = i + 1 }
            guard await pause(0.1) else { return }
        }
        guard await pause(Ease.appear - 0.1 + 0.5) else { return }

        for r in rolls.pending { rolls.reveal(r) }
        revealStep = .done
        if week != nil { openWeek(after: 0) }
    }

    /// Waits, and says whether the library is still open.
    private func pause(_ seconds: Double) async -> Bool {
        try? await Task.sleep(for: .seconds(seconds))
        return !Task.isCancelled
    }

    // MARK: Past rolls (5.3)

    private var pastRolls: [Roll] {
        rolls.revealedRolls.filter { roll in
            roll.id != revealing?.id && !heldBack.contains(roll.id) && (filter == nil || roll.stockID == filter?.id)
        }
    }

    private func rollBlock(_ roll: Roll) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: Space.s5)
            heading(roll)
            Color.clear.frame(height: Space.s2)
            photos(roll, frames: rolls.kept(roll), ground: true) { _ in true }
        }
    }

    private func heading(_ roll: Roll) -> some View {
        ZStack(alignment: .topLeading) {
            Text(Words.rollName(roll.developsAt)).type(Size.body).at(baseline: 18.5, x: Space.s4, size: Size.body)
            Text(Film.named(roll.stockID).name).type(Size.small, Ink.two)
                .at(baseline: 18.5, x: size.width - Space.s4, size: Size.small, .trailing)
        }
        .frame(width: size.width, height: 25.2, alignment: .topLeading)
    }

    private func rows(for frames: [FlickerRoll.Frame]) -> [Justify.Row] {
        Justify.rows(frames.map { Aspects.of($0.developedFile, turn: rolls.note($0.id).turn) }, width: rowWidth)
    }

    private func photos(_ roll: Roll, frames: [FlickerRoll.Frame], ground: Bool, shown: @escaping (Int) -> Bool) -> some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            ForEach(Array(rows(for: frames).enumerated()), id: \.offset) { _, row in
                HStack(spacing: Space.s1) {
                    ForEach(Array(row.range.enumerated()), id: \.element) { k, i in
                        let frame = frames[i]
                        Tile(file: frame.developedFile, turn: rolls.note(frame.id).turn, ground: ground)
                            .frame(width: row.widths[k], height: row.height)
                            .opacity(shown(i) ? 1 : 0)
                            .contentShape(Rectangle())
                            .onTapGesture { openPhoto(roll, i) }
                            .accessibilityLabel(rolls.note(frame.id).name ?? "Frame \(frame.number)")
                            .accessibilityAddTraits(.isButton)
                    }
                }
            }
        }
        .padding(.horizontal, Space.s2)
    }

    // MARK: Back to the camera

    /// Not while the reveal plays, a swipe is under way, or settings is open (as in Play).
    private func canPull() -> Bool {
        !swiping && !settingsOpen && (revealing == nil || revealStep == .done)
    }

    /// iOS's rubber band, as Play has it: the library comes down about half as far as the finger.
    private func band(_ d: CGFloat) -> CGFloat {
        let h: CGFloat = 874
        return (1 - 1 / (d * 0.55 / h + 1)) * h
    }

    /// The finger is `d` past the pull's first 12 points. The library follows it with no lag and thins out evenly,
    /// gone by 80, where letting go opens the camera.
    private func pullMoved(_ d: CGFloat) {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) {
            pulling = true
            shift = band(d)
            shown = d >= 80 ? 0 : 1 - 0.9 * Double(d) / 80
        }
    }

    /// Let go past 80, or with a quick flick down from anywhere: what's left of the library fades out in that part of
    /// Fade, and keeps going the way it was thrown, at the speed it was let go. Short of that, it goes back over Move.
    private func pullEnded(_ d: CGFloat, speed: CGFloat) {
        if d >= 80 || speed > 0.8 {
            let fade = Ease.appear * shown
            let to = band(d + min(3, max(speed, 0.4)) * CGFloat(fade * 1000))
            withAnimation(.linear(duration: fade)) { shown = 0; shift = to }
            DispatchQueue.main.asyncAfter(deadline: .now() + fade + 0.02) { toCamera() }
        } else {
            withAnimation(Ease.move()) { shift = 0 }
            withAnimation(.linear(duration: Ease.slide)) { shown = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + Ease.slide + 0.02) { if shift == 0 { pulling = false } }
        }
    }

    private var swipeRight: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { g in
                let dx = g.translation.width, dy = g.translation.height
                if !swiping && !pulling && dx > 12 && abs(dx) > abs(dy) { swiping = true }
                if swiping { swipeX = max(0, dx * 0.6) }
            }
            .onEnded { g in
                guard swiping else { return }
                let dx = g.translation.width, dy = g.translation.height
                if dx > 90 && abs(dx) > abs(dy) {
                    withAnimation(Ease.move(Ease.quick)) { swipeX = size.width }
                    withAnimation(.linear(duration: Ease.quick)) { shown = 0 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { toCamera() }
                } else {
                    withAnimation(Ease.move(Ease.quick)) { swipeX = 0 }
                }
                swiping = false
            }
    }

    /// The camera icon, or a tap on this week's section: not designed yet, so the library fades over Move.
    private func leave() {
        withAnimation(.linear(duration: Ease.slide)) { shown = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + Ease.slide) { toCamera() }
    }
}

/// Settings' three dots. viewBox 20 by 4.
private struct Dots: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let s = min(rect.width / 20, rect.height / 4)
        for x in [2.0, 10.0, 18.0] {
            p.addEllipse(in: CGRect(x: rect.minX + (x - 1.6) * s, y: rect.minY + 0.4 * s, width: 3.2 * s, height: 3.2 * s))
        }
        return p
    }
}

/// Reaches the library's own scroll view to follow a pull down from its top, as Play does (Library v10 · C): the
/// scroll view stays put at the top while the library itself moves, so iOS's own bounce never springs it back as it
/// goes. Scrolling, and the bounce at the bottom, are left as they are.
private struct PullHook: UIViewRepresentable {
    var canPull: () -> Bool
    var moved: (CGFloat) -> Void
    var ended: (_ d: CGFloat, _ speed: CGFloat) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> Probe {
        let v = Probe()
        v.isUserInteractionEnabled = false
        v.coordinator = context.coordinator
        context.coordinator.hook = self
        return v
    }

    func updateUIView(_ v: Probe, context: Context) { context.coordinator.hook = self }

    final class Probe: UIView {
        weak var coordinator: Coordinator?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            var v = superview
            while let s = v, !(s is UIScrollView) { v = s.superview }
            if let scroll = v as? UIScrollView { coordinator?.attach(scroll) }
        }
    }

    final class Coordinator: NSObject {
        var hook: PullHook?
        private weak var scroll: UIScrollView?
        /// Started at the top and still could become a pull.
        private var deciding = false
        private var pulling = false
        private var lastD: CGFloat = 0
        private var samples: [(t: CFTimeInterval, d: CGFloat)] = []

        func attach(_ s: UIScrollView) {
            guard scroll !== s else { return }
            scroll?.panGestureRecognizer.removeTarget(self, action: nil)
            scroll = s
            s.panGestureRecognizer.addTarget(self, action: #selector(panned(_:)))
        }

        private var top: CGFloat { -(scroll?.adjustedContentInset.top ?? 0) }

        /// Holds the scroll view at its top. Runs after the scroll view's own handling of the same touch, so its
        /// bounce never shows.
        private func pin() {
            guard let s = scroll, s.contentOffset.y != top else { return }
            s.setContentOffset(CGPoint(x: s.contentOffset.x, y: top), animated: false)
        }

        @objc private func panned(_ g: UIPanGestureRecognizer) {
            guard let s = scroll, let hook else { return }
            // In the window's points, since the library itself moves under the finger.
            let t = g.translation(in: nil)
            switch g.state {
            case .began:
                deciding = s.contentOffset.y <= top + 0.5 && hook.canPull()
                pulling = false
                lastD = 0
                samples = []
                if deciding && t.y > 0 { pin() }
            case .changed:
                if deciding {
                    if t.y > 12 && abs(t.x) < t.y { deciding = false; pulling = true }
                    else if t.y < 0 || abs(t.x) > max(t.y, 12) { deciding = false }
                    else { pin() }
                }
                guard pulling else { return }
                pin()
                let d = max(0, t.y - 12)
                lastD = d
                let now = CACurrentMediaTime()
                samples.append((now, d))
                while samples.count > 2 && now - samples[0].t > 0.1 { samples.removeFirst() }
                hook.moved(d)
            case .ended, .cancelled, .failed:
                if pulling {
                    pin()
                    hook.ended(lastD, speed)
                }
                deciding = false
                pulling = false
            default:
                break
            }
        }

        /// Points a millisecond, down, over the last 120 milliseconds of the pull, as Play measures it.
        private var speed: CGFloat {
            let now = CACurrentMediaTime()
            let recent = samples.filter { now - $0.t < 0.12 }
            guard recent.count >= 2, let first = recent.first, let last = recent.last else { return 0 }
            return (last.d - first.d) / CGFloat(max(1, (last.t - first.t) * 1000))
        }
    }
}

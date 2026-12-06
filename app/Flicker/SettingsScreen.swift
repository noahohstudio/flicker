import SwiftUI

/// What settings remembers. Both switches start on.
enum Prefs {
    static let labDay = "labDayNotification"
    static let saveToPhotos = "saveToPhotos"

    /// Save to Photos: each photo goes to the camera roll as it develops (Noah, December 3, "Saved automatically"),
    /// unless it's turned off here.
    static var savesToPhotos: Bool { UserDefaults.standard.object(forKey: saveToPhotos) as? Bool ?? true }
}

/// The two pages settings opens (Library v12 · A; Noah, December 6: "A, one line each").
enum SettingsPage: String {
    case privacy, rules

    var title: String { self == .privacy ? "Privacy policy" : "Weekly page rules" }

    /// The draft each page shows, carried in the app from docs/ (app/Flicker/Pages links to it), so the page is as
    /// current as the draft at every build.
    var file: String { self == .privacy ? "privacy-policy" : "weekly-page-rules" }

    /// Play's words when the draft can't be read.
    var missing: String {
        self == .privacy
            ? "The privacy policy couldn’t be read here."
            : "Not written yet [?]. Technicals is writing the official rules. They will say that Apple isn’t a sponsor, and that no purchase is necessary to enter or win."
    }
}

/// Settings: the three dots in the library's top bar open it as a sheet, built like the film sheet. Each line is one
/// setting (Library v4 · A), with the privacy policy and the weekly page rules added on December 6 (Library v12 · A).
/// The two pages slide in from the right over the sheet, on Move.
struct SettingsSheet: View {
    @Binding var open: Bool
    /// Where a page starts under the status bar: the prototype's 54.
    let top: CGFloat
    let size: CGSize

    @AppStorage(Prefs.labDay) private var labDay = true
    @AppStorage(Prefs.saveToPhotos) private var saveToPhotos = true
    @State private var sheetHeight: CGFloat = 404
    @State private var page: SettingsPage?
    @State private var pageOpen = false

    private static let ground = Color(red: 0x0c / 255, green: 0x0c / 255, blue: 0x0b / 255)

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.6)
                .frame(width: size.width, height: size.height)
                .contentShape(Rectangle())
                .onTapGesture { open = false }
                .opacity(open ? 1 : 0)
                .animation(.linear(duration: Ease.slide), value: open)
                .allowsHitTesting(open)

            sheet
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { sheetHeight = $0 }
                .offset(y: size.height - (open ? sheetHeight : 0))
                .animation(Ease.move(), value: open)
                .accessibilityHidden(!open)

            if let page {
                DocumentPage(page: page, top: top, size: size) {
                    pageOpen = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + Ease.slide) { if !pageOpen { self.page = nil } }
                }
                .offset(x: pageOpen ? 0 : size.width)
                .animation(Ease.move(), value: pageOpen)
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .allowsHitTesting(open)
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Settings").type(Size.small, Ink.three).frame(height: Size.small * 1.4)
            Color.clear.frame(height: Space.s2)
            Ink.rule.frame(height: 1)
            row("Lab Day notification", value: labDay ? "On" : "Off", dim: !labDay) { labDay.toggle() }
            row("Save to Photos", value: saveToPhotos ? "On" : "Off", dim: !saveToPhotos) { saveToPhotos.toggle() }
            // Not built until the purchases are chosen; whether it stays at all is Noah's call.
            row("Restore purchases", action: nil)
            row("Privacy policy") { show(.privacy) }
            row("Weekly page rules") { show(.rules) }
            // What About Flecker opens isn't designed; it shows the version, as Play does.
            row("About Flecker", value: Self.version, action: nil)
        }
        .padding(.top, Space.s5 + 1)
        .padding(.horizontal, Space.s4)
        .padding(.bottom, 48)
        .frame(width: size.width, alignment: .leading)
        .background(Self.ground)
        .overlay(alignment: .top) { Ink.rule.frame(height: 1) }
    }

    private func row(_ word: String, value: String? = nil, dim: Bool = false, action: (() -> Void)?) -> some View {
        let line = HStack(spacing: 0) {
            Text(word).type(Size.body)
            Spacer(minLength: Space.s3)
            if let value { Text(value).type(Size.body, dim ? Ink.three : Ink.two) }
        }
        .frame(height: 48)
        .contentShape(Rectangle())
        return VStack(spacing: 0) {
            if let action {
                Button(action: action) { line }.buttonStyle(.plain)
            } else {
                line
            }
            Ink.rule.frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private func show(_ p: SettingsPage) {
        page = p
        DispatchQueue.main.async { pageOpen = true }
    }

    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
}

/// A page settings opens: a way back to settings, the title, and the draft as plain type (Library v12 · A, settings.js):
/// headings, paragraphs and lists, no emphasis (never italics), links as their words.
private struct DocumentPage: View {
    let page: SettingsPage
    let top: CGFloat
    let size: CGSize
    let back: () -> Void

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 0) {
                Color.clear.frame(height: top)
                Button(action: back) {
                    HStack(spacing: Space.s2) {
                        Chevron().stroke(Ink.two, lineWidth: 1.3).frame(width: 9, height: 15)
                        Text("Settings").type(Size.body, Ink.two)
                    }
                    .frame(height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Color.clear.frame(height: Space.s2)
                Text(page.title).type(Size.large).frame(height: Size.large * 1.15, alignment: .center)
                ForEach(Array(Self.blocks(page).enumerated()), id: \.offset) { _, block in
                    blockView(block)
                }
                Color.clear.frame(height: 64)
            }
            .padding(.horizontal, Space.s4)
            .frame(width: size.width, alignment: .leading)
        }
        .scrollIndicators(.hidden)
        .frame(width: size.width, height: size.height)
        .background(Color.black)
    }

    // MARK: The draft as blocks

    enum Block { case heading(String), paragraph(String), list([String]) }

    @ViewBuilder private func blockView(_ block: Block) -> some View {
        switch block {
        case .heading(let s):
            words(s, Ink.one, medium: true).padding(.top, Space.s5)
        case .paragraph(let s):
            words(s, Ink.two).padding(.top, Space.s3)
        case .list(let items):
            VStack(alignment: .leading, spacing: Space.s2) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    words(item, Ink.two)
                        .padding(.leading, Space.s4)
                        .overlay(alignment: .topLeading) { Ink.three.frame(width: 7, height: 1).offset(x: 4, y: 0.78 * Size.body) }
                }
            }
            .padding(.top, Space.s3)
        }
    }

    /// Words at 18 on lines 1.4 apart, as the pages set them, with the line's half leading above and below.
    private func words(_ s: String, _ color: Color, medium: Bool = false) -> some View {
        let gap = max(0, Size.body * 1.4 - Garamond.lineHeight(Size.body))
        return Text(s).type(Size.body, color, medium: medium)
            .lineSpacing(gap)
            .padding(.vertical, gap / 2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    static func blocks(_ page: SettingsPage) -> [Block] {
        guard let url = Bundle.main.url(forResource: page.file, withExtension: "md"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [.paragraph(page.missing)] }
        // From the first heading on: the draft's notes to us sit above it.
        let from = text.range(of: "\n## ").map { text[$0.lowerBound...] } ?? Substring(text)
        return parse(String(from))
    }

    static func parse(_ text: String) -> [Block] {
        var out: [Block] = []
        var para: [String] = []
        var list: [String]?
        func endPara() { if !para.isEmpty { out.append(.paragraph(clean(para.joined(separator: " ")))); para = [] } }
        func endList() { if let l = list { out.append(.list(l.map(clean))); list = nil } }
        for raw in text.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.allSatisfy({ $0 == "-" }) && line.count >= 3 { endPara(); endList(); continue }
            if line.hasPrefix("#") {
                endPara(); endList()
                out.append(.heading(clean(String(line.drop(while: { $0 == "#" })).trimmingCharacters(in: .whitespaces))))
                continue
            }
            if let item = listItem(line) { endPara(); list = (list ?? []) + [item]; continue }
            if list != nil, raw.hasPrefix("  ") { list![list!.count - 1] += " " + line; continue }
            endList()
            para.append(line)
        }
        endPara(); endList()
        return out
    }

    private static func listItem(_ line: String) -> String? {
        if line.hasPrefix("- ") || line.hasPrefix("* ") { return String(line.dropFirst(2)).trimmingCharacters(in: .whitespaces) }
        if let dot = line.firstIndex(of: "."), line[..<dot].allSatisfy(\.isNumber), !line[..<dot].isEmpty,
           line[line.index(after: dot)...].hasPrefix(" ") {
            return String(line[line.index(after: dot)...]).trimmingCharacters(in: .whitespaces)
        }
        return nil
    }

    /// Links become their words; ** * and ` go.
    private static func clean(_ s: String) -> String {
        s.replacingOccurrences(of: #"\[([^\]]+)\]\([^)]*\)"#, with: "$1", options: .regularExpression)
            .replacingOccurrences(of: #"\*\*|\*|`"#, with: "", options: .regularExpression)
    }
}

/// The way back to settings. viewBox 9 by 15, as settings.js draws it.
private struct Chevron: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 7.5, y: 1.5)); p.addLine(to: CGPoint(x: 1.5, y: 7.5)); p.addLine(to: CGPoint(x: 7.5, y: 13.5))
        let s = min(rect.width / 9, rect.height / 15)
        return p.applying(CGAffineTransform(a: s, b: 0, c: 0, d: s, tx: rect.minX, ty: rect.minY))
    }
}

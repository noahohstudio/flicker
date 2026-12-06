import ImageIO
import SwiftUI

/// Each developed photo's shape, read once from the file's header.
@MainActor
enum Aspects {
    private static var cache: [String: CGFloat] = [:]

    /// Width over height, after the photo's turn (a quarter or three quarter turn swaps it).
    static func of(_ file: String?, turn: Int = 0) -> CGFloat {
        var a: CGFloat = 3.0 / 4
        if let file {
            if let hit = cache[file] { a = hit } else {
                if let url = Files.photo(file), let src = CGImageSourceCreateWithURL(url as CFURL, nil),
                   let p = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any],
                   let w = (p[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue,
                   let h = (p[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue, w > 0, h > 0 {
                    let orientation = (p[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
                    a = orientation >= 5 ? h / w : w / h
                }
                cache[file] = a
            }
        }
        return turn % 2 == 1 ? 1 / a : a
    }
}

/// Rows of photos at one height each, every row filling the width exactly, frames never cropped
/// ("true sizes, no space to spare"). Ported from justify() in design/ui/data.js (SPEC 5.3).
enum Justify {
    struct Row {
        let range: Range<Int>
        let height: CGFloat
        let widths: [CGFloat]
    }

    static func rows(_ a: [CGFloat], width: CGFloat, gap: CGFloat = Space.s1, target: CGFloat = 112) -> [Row] {
        let n = a.count
        guard n > 0 else { return [] }
        func height(_ j: Int, _ i: Int) -> CGFloat { (width - gap * CGFloat(i - j - 1)) / a[j..<i].reduce(0, +) }
        var best = [CGFloat](repeating: .infinity, count: n + 1)
        var cut = [Int](repeating: 0, count: n + 1)
        best[0] = 0
        for i in 1...n {
            for j in max(0, i - 5)..<i {
                let h = height(j, i)
                let cost = best[j] + (h - target) * (h - target) + (h > 1.9 * target ? 1_000_000 : 0)
                if cost < best[i] { best[i] = cost; cut[i] = j }
            }
        }
        var rows: [Row] = []
        var i = n
        while i > 0 {
            let j = cut[i], h = height(j, i)
            rows.insert(Row(range: j..<i, height: h, widths: a[j..<i].map { $0 * h }), at: 0)
            i = j
        }
        return rows
    }

    static func height(_ rows: [Row], gap: CGFloat = Space.s1) -> CGFloat {
        rows.reduce(0) { $0 + $1.height } + gap * CGFloat(max(0, rows.count - 1))
    }
}

/// One developed photo, drawn turned in a box of its turned shape. Shows #0b0b0a until it loads.
struct Tile: View {
    let file: String?
    var turn = 0
    var longEdge: CGFloat = 480
    var ground = true
    var loaded: ((Bool) -> Void)?
    @State private var image: UIImage?

    static let groundColor = Color(red: 0x0b / 255, green: 0x0b / 255, blue: 0x0a / 255)

    var body: some View {
        GeometryReader { g in
            let odd = turn % 2 == 1
            ZStack {
                if ground { Tile.groundColor }
                if let image {
                    Image(uiImage: image).resizable().interpolation(.high)
                        .frame(width: odd ? g.size.height : g.size.width, height: odd ? g.size.width : g.size.height)
                        .rotationEffect(.degrees(Double(turn) * 90))
                        .frame(width: g.size.width, height: g.size.height)
                }
            }
        }
        .onAppear(perform: load)
        .onChange(of: file) { _, _ in load() }
    }

    private func load() {
        guard let file else { image = nil; loaded?(false); return }
        Darkroom.shared.thumbnail(file, longEdge: longEdge) { img in
            image = img
            loaded?(img != nil)
        }
    }
}

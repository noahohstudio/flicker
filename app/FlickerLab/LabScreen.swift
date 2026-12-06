import FlickerDevelop
import SwiftUI

/// Every shot, developed with the current tuning of its stock. Tap one to tune.
struct LabScreen: View {
    @EnvironmentObject var library: FrameLibrary
    @EnvironmentObject var tuning: Tuning
    @Environment(\.dismiss) private var dismiss
    @State private var path: [ShotFrame] = []
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                if library.frames.isEmpty {
                    Text("No frames yet. Take a few photos, then come back to tune them.")
                        .font(.light(15)).foregroundStyle(Ink.secondary)
                        .multilineTextAlignment(.center)
                        .padding(48)
                } else {
                    LazyVGrid(columns: columns, spacing: 2) {
                        ForEach(library.frames) { frame in
                            NavigationLink(value: frame) {
                                Thumb(frame: frame, stock: tuning.stock(frame.stockID))
                            }
                            .contextMenu {
                                Button("Delete test shot", role: .destructive) { library.delete(frame) }
                            }
                        }
                    }
                }
            }
            .background(Ink.paper.ignoresSafeArea())
            .navigationTitle("Lab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Camera") { dismiss() }.font(.light(17))
                }
            }
            .navigationDestination(for: ShotFrame.self) { frame in
                DevelopScreen(frame: frame)
            }
        }
        .onAppear {
            // for checking in the simulator
            if ProcessInfo.processInfo.arguments.contains("-openFirst"), let f = library.frames.first { path = [f] }
        }
    }
}

struct Thumb: View {
    let frame: ShotFrame
    let stock: Stock
    @State private var image: UIImage?

    var body: some View {
        Color.black
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay {
                if let image { Image(uiImage: image).resizable().scaledToFill() }
            }
            .clipped()
            .overlay(alignment: .bottomLeading) {
                Text("\(frame.number) · \(stock.name)" + (frame.rawFile == nil ? " · no RAW" : ""))
                    .font(.light(10)).foregroundStyle(Ink.primary.opacity(0.85))
                    .padding(5)
            }
            .task(id: "\(frame.chosenExposure)-\(Tuning.json(stock))") {
                DevelopEngine.shared.thumbnail(frame, stock: stock) { image = $0 }
            }
    }
}

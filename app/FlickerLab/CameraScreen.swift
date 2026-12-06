import AVKit
import FlickerDevelop
import SwiftUI

/// The camera: the plain scene, the shutter, the stock, the film exposure dial and the meter. The volume buttons and
/// the Camera Control fire the shutter too.
struct CameraScreen: View {
    @EnvironmentObject var library: FrameLibrary
    @EnvironmentObject var tuning: Tuning
    @StateObject private var camera = Camera()
    @Environment(\.scenePhase) private var phase
    @State private var showLab = false
    @State private var focusMark: CGPoint?
    @State private var lastThumb: UIImage?

    var body: some View {
        VStack(spacing: 0) {
            stockPicker
                .padding(.top, 8)
                .padding(.bottom, 14)

            viewfinder

            VStack(spacing: 18) {
                VStack(spacing: 4) {
                    exposure
                    Text(meterText)
                        .font(.light(11)).foregroundStyle(Ink.tertiary)
                }
                HStack {
                    labButton.frame(width: 64, alignment: .leading)
                    Spacer()
                    shutter
                    Spacer()
                    Text(library.frames.isEmpty ? "" : "\(library.frames.count)")
                        .font(.light(13)).foregroundStyle(Ink.tertiary)
                        .frame(width: 64, alignment: .trailing)
                }
                .padding(.horizontal, 28)
                Text(camera.formatNote)
                    .font(.light(11)).foregroundStyle(Ink.tertiary)
            }
            .padding(.top, 18)
            Spacer(minLength: 0)
        }
        .background(Color.black.ignoresSafeArea())
        .statusBarHidden()
        .onAppear {
            camera.start(); refreshThumb()
            if ProcessInfo.processInfo.arguments.contains("-openLab") { showLab = true }   // for checking in the simulator
        }
        .onChange(of: phase) { _, p in p == .active ? camera.resume() : camera.stop() }
        .onCameraCaptureEvent { event in
            if event.phase == .ended { shoot() }
        }
        .fullScreenCover(isPresented: $showLab, onDismiss: { camera.resume(); refreshThumb() }) {
            LabScreen().environmentObject(library).environmentObject(tuning)
        }
    }

    // MARK: Parts

    private var stockPicker: some View {
        HStack(spacing: 22) {
            ForEach(Tuning.ids, id: \.self) { id in
                Button { tuning.currentID = id; refreshThumb() } label: {
                    Text(Tuning.original(id).name + (tuning.isTuned(id) ? "·" : ""))
                        .font(.light(17))
                        .foregroundStyle(tuning.currentID == id ? Ink.primary : Ink.tertiary)
                }
            }
        }
    }

    private var viewfinder: some View {
        ZStack {
            switch camera.status {
            case .denied:
                message("Camera access is off.\nSettings › Flicker Lab › Camera.")
            case .failed(let why):
                message(why)
            default:
                CameraPreview(session: camera.session) { devicePoint in
                    camera.focus(at: devicePoint)
                }
                .overlay(alignment: .topLeading) { focusOverlay }
                .simultaneousGesture(SpatialTapGesture().onEnded { v in
                    focusMark = v.location
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { focusMark = nil }
                })
            }
            if camera.flash { Color.black }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .clipped()
    }

    @ViewBuilder private var focusOverlay: some View {
        if let p = focusMark {
            Rectangle().stroke(Ink.primary.opacity(0.8), lineWidth: 1)
                .frame(width: 64, height: 64)
                .position(p)
        }
    }

    private var exposure: some View {
        HStack(spacing: 14) {
            Button { step(-1 / 3) } label: { Text("−").font(.light(22)).frame(width: 36, height: 30) }
            Text("Film " + evText(Double(camera.filmExposure)))
                .font(.light(15))
                .foregroundStyle(camera.filmExposure == 0 ? Ink.secondary : Ink.primary)
                .frame(minWidth: 104)
                .onTapGesture { camera.setFilmExposure(0) }
            Button { step(1 / 3) } label: { Text("+").font(.light(22)).frame(width: 36, height: 30) }
        }
        .foregroundStyle(Ink.primary)
    }

    private var shutter: some View {
        Button(action: shoot) {
            ZStack {
                Circle().stroke(Ink.primary, lineWidth: 1.5).frame(width: 76, height: 76)
                Circle().fill(Ink.primary).frame(width: 64, height: 64)
            }
        }
        .buttonStyle(ShutterStyle())
        .disabled(camera.status != .ready)
        .accessibilityLabel("Shutter")
    }

    private var labButton: some View {
        Button { camera.stop(); showLab = true } label: {
            ZStack {
                if let t = lastThumb {
                    Image(uiImage: t).resizable().scaledToFill()
                } else {
                    Rectangle().fill(Ink.paper)
                }
            }
            .frame(width: 48, height: 48)
            .clipped()
            .overlay(alignment: .bottomTrailing) {
                if camera.saving > 0 { ProgressView().controlSize(.mini).padding(3) }
            }
        }
        .accessibilityLabel("Lab")
    }

    private func message(_ text: String) -> some View {
        ZStack {
            Ink.paper
            Text(text).font(.light(15)).foregroundStyle(Ink.secondary).multilineTextAlignment(.center).padding(32)
        }
    }

    // MARK: Actions

    private func shoot() {
        guard camera.status == .ready else { return }
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        camera.shoot(number: library.nextNumber, stockID: tuning.currentID) { frame in
            guard let frame else { return }
            library.add(frame)
            refreshThumb()
        }
    }

    private func step(_ d: Float) { camera.setFilmExposure(camera.filmExposure + d) }

    /// The meter, for tuning: the scene's light and what the film would make of it. Never a warning.
    private var meterText: String {
        guard let ev = camera.sceneEV else { return " " }
        let stock = tuning.stock(tuning.currentID)
        let r = ExposureResponse.of(stock)
        let e = FilmExposure(captureBias: 0, chosen: Double(camera.filmExposure), sceneEV100: ev)
        let under = e.lowLight(r)
        let light = under > 0 ? String(format: "low light, %.2g under: %@", under, r.digital ? "noisier" : "grainier")
                              : "good light for \(stock.name)"
        return String(format: "Scene EV %.1f · ", ev) + light
    }

    private func refreshThumb() {
        guard let f = library.frames.first else { lastThumb = nil; return }
        DevelopEngine.shared.thumbnail(f, stock: tuning.stock(tuning.currentID)) { lastThumb = $0 }
    }

}

struct ShutterStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

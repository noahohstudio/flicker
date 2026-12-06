import SwiftUI

/// The two main screens (Noah, December 3: "just 2 main screens, camera and library"). The camera is always
/// underneath; the library opens over it, and a photo opens over the library. The app opens on the camera.
struct RootView: View {
    @EnvironmentObject private var rolls: Rolls
    @EnvironmentObject private var camera: Camera
    @Environment(\.scenePhase) private var phase

    @State private var library = false
    @State private var photo: OpenPhoto?
    /// The library is being pulled or swiped away, so the camera underneath should be live.
    @State private var peeking = false

    struct OpenPhoto: Equatable {
        let roll: UUID
        let index: Int
    }

    var body: some View {
        GeometryReader { geo in
            // Read inside the safe area, drawn over the whole screen.
            let insets = geo.safeAreaInsets
            let size = CGSize(width: geo.size.width + insets.leading + insets.trailing,
                              height: geo.size.height + insets.top + insets.bottom)
            // The prototypes start their pages 54 below the top, under their own status bar; on iPhone 17 that's the
            // real status bar less 8.
            let top = max(insets.top - 8, 12)
            let layout = CameraLayout(size: size, safeTop: insets.top)
            ZStack(alignment: .topLeading) {
                CameraScreen(layout: layout, front: !library, openLibrary: openLibrary)

                if library {
                    LibraryScreen(top: top, size: size, toCamera: closeLibrary, peek: { peeking = $0 }) { roll, index in
                        withAnimation(.linear(duration: Ease.slide)) { photo = OpenPhoto(roll: roll.id, index: index) }
                    }
                    .transition(.opacity)
                }

                if let photo {
                    PhotoScreen(rollID: photo.roll, index: photo.index, top: top, size: size) {
                        var t = Transaction(); t.disablesAnimations = true
                        withTransaction(t) { self.photo = nil }
                    }
                    .transition(.opacity)
                }
            }
            .frame(width: size.width, height: size.height)
            .offset(x: -insets.leading, y: -insets.top)
        }
        .background(Color.black.ignoresSafeArea())
        .modifier(DevelopWhenDue())
        .onAppear {
            camera.start()
            updateCamera(delay: 0)
        }
        .onChange(of: cameraWanted) { _, _ in updateCamera(delay: 0.6) }
    }

    // MARK: Moving between the screens

    /// Not designed yet (app/SPEC.md, section 8): the library fades in over Move.
    private func openLibrary() {
        withAnimation(.linear(duration: Ease.slide)) { library = true }
    }

    /// The library has already faded or slid itself away; it goes at once.
    private func closeLibrary() {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { library = false; photo = nil; peeking = false }
    }

    // MARK: The camera's session

    /// The camera runs only while it can be seen and can take a photo: not under the library, not when out of film.
    /// So the green camera light never shows for nothing.
    private var cameraWanted: Bool {
        phase == .active && (!library || peeking) && rolls.camera != .outOfFilm
    }

    private func updateCamera(delay: Double) {
        let wanted = cameraWanted
        Places.shared.watch(wanted)
        if wanted {
            camera.resume()
        } else {
            // Stops a moment later, once whatever covers the viewfinder has faded in over it.
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { if !cameraWanted { camera.stop() } }
        }
    }
}

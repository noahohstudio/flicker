import SwiftUI

/// Test controls for builds on Noah's phone, like Play's buttons: go to Monday at 8 am to see the rolls develop, come
/// back to now, or start over. Only in Debug and Internal builds. The App Store build (Release) compiles none of it,
/// since Apple's 2.5.19 rules out hidden features.
extension View {
    func internalControls() -> some View {
        #if INTERNAL
        modifier(InternalControls())
        #else
        self
        #endif
    }
}

#if INTERNAL
private struct InternalControls: ViewModifier {
    @EnvironmentObject var rolls: Rolls
    @State private var open = false

    func body(content: Content) -> some View {
        content
            .onLongPressGesture(minimumDuration: 1.2) { open = true }
            // An alert, centred on the screen: a dialog anchors to the edge print's place before it's moved, so it
            // could open out of sight.
            .alert("Internal build", isPresented: $open) {
                Button("Go to Monday, 8 am") { rolls.goToLabDay() }
                if rolls.offset != 0 { Button("Back to now") { rolls.backToNow() } }
                Button("Start over", role: .destructive) { rolls.startOver() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(rolls.offset == 0 ? "The clock is the real one." : "The clock is moved on to \(rolls.now.formatted(date: .complete, time: .shortened)).")
            }
    }
}
#endif

/// A plain record of what the shutter and the capture did, for builds on Noah's phone only, so a frame that never
/// arrives can be traced. It stays in the app's own folder (Flecker/internal-log.txt), holds no photo and no place, and
/// the App Store build (Release) has none of it.
enum InternalLog {
    static func note(_ line: @autoclosure () -> String) {
        #if INTERNAL
        let text = "\(Date().formatted(.iso8601)) \(line())\n"
        let url = Files.root.appending(path: "internal-log.txt")
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(Data(text.utf8))
            try? handle.close()
        } else {
            try? Data(text.utf8).write(to: url)
        }
        #endif
    }
}

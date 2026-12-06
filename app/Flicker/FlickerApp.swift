import BackgroundTasks
import SwiftUI

/// Flecker: an iPhone film camera. Two rolls of 12 a week, each with its own film, and the photos arrive on Monday
/// at 8 am. Two main screens, the camera and the library (Noah, December 3: "just 2 main screens, camera and
/// library. Lets keep it simple and functional"). This first build has only the pieces chosen on the desk (Noah,
/// December 6: "Chosen pieces only"); purchases, sending, settings and first run join as they're chosen.
@main
struct FlickerApp: App {
    @ObservedObject private var rolls = Rolls.shared
    @StateObject private var camera = Camera()
    @Environment(\.scenePhase) private var phase

    init() { Overnight.register() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(rolls)
                .environmentObject(camera)
                .preferredColorScheme(.dark)
                .onChange(of: phase) { _, now in
                    if now == .active { rolls.refresh() }
                    if now == .background { Overnight.schedule() }
                }
        }
    }
}

/// Keeps developing whatever's due: frames whose Monday has come, one at a time, in the background of the app.
struct DevelopWhenDue: ViewModifier {
    @EnvironmentObject var rolls: Rolls
    /// Frames that couldn't develop this session, so one bad file never stops the rest.
    @State private var failed = Set<UUID>()

    func body(content: Content) -> some View {
        content.onChange(of: rolls.now, initial: true) { _, _ in developNext() }
    }

    private func developNext() {
        guard let next = rolls.waitingToDevelop.first(where: { !failed.contains($0.frame.id) }) else { return }
        Darkroom.shared.develop(next.frame, stockID: next.roll.stockID) { file, version in
            if let file {
                rolls.developed(roll: next.roll.id, frame: next.frame.id, file: file, stockVersion: version)
            } else {
                failed.insert(next.frame.id)
            }
            developNext()
        }
    }
}

/// Developing overnight: while the phone charges, frames develop in the background, so Monday's photos are ready at
/// 8 am. They stay hidden until their roll arrives. Whatever isn't done develops when the app opens.
enum Overnight {
    static let id = "com.noaoh.flecker.develop"

    static func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: id, using: .main) { task in
            MainActor.assumeIsolated { run(task as! BGProcessingTask) }
        }
    }

    @MainActor
    static func schedule() {
        guard !Rolls.shared.undeveloped.isEmpty else { return }
        let request = BGProcessingTaskRequest(identifier: id)
        request.requiresExternalPower = true
        request.requiresNetworkConnectivity = false
        try? BGTaskScheduler.shared.submit(request)
    }

    @MainActor
    private static func run(_ task: BGProcessingTask) {
        var stopped = false
        var failed = Set<UUID>()
        task.expirationHandler = { stopped = true }
        func next() {
            guard !stopped, let item = Rolls.shared.undeveloped.first(where: { !failed.contains($0.frame.id) }) else {
                task.setTaskCompleted(success: !stopped)
                schedule()
                return
            }
            Darkroom.shared.develop(item.frame, stockID: item.roll.stockID) { file, version in
                if let file {
                    Rolls.shared.developed(roll: item.roll.id, frame: item.frame.id, file: file, stockVersion: version)
                } else {
                    failed.insert(item.frame.id)
                }
                next()
            }
        }
        next()
    }
}

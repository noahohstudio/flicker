import CoreLocation
import Foundation

/// Where each frame was taken, for the photo's Place (Noah, December 6: "Ask at the first frame"). Flecker asks for
/// location once, at the first photo. Each frame keeps where it was taken on the phone; nothing goes to a server of
/// ours. Turning a position into a place name ("McCarren Park, Brooklyn") asks Apple's maps service, when the photo's
/// details open.
@MainActor
final class Places: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = Places()

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    @Published private(set) var status: CLAuthorizationStatus
    private(set) var latest: CLLocation?
    private var watching = false

    override init() {
        status = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var allowed: Bool { status == .authorizedWhenInUse || status == .authorizedAlways }

    /// At the first frame: asks once. After that the answer stands (changed only in Settings).
    func askAtFirstFrame() {
        if status == .notDetermined { manager.requestWhenInUseAuthorization() }
    }

    /// Keeps a position ready while the camera is on screen, so a frame can be placed the moment it's taken.
    func watch(_ on: Bool) {
        watching = on
        if on && allowed { manager.startUpdatingLocation() } else { manager.stopUpdatingLocation() }
    }

    /// Where the phone is now, if location is on and the fix is recent.
    var now: CLLocation? {
        guard allowed, let l = latest, -l.timestamp.timeIntervalSinceNow < 120 else { return nil }
        return l
    }

    /// A place name for a position: the park, landmark or street, then the town. Asks Apple's maps service.
    func name(latitude: Double, longitude: Double) async -> String? {
        let marks = try? await geocoder.reverseGeocodeLocation(CLLocation(latitude: latitude, longitude: longitude))
        guard let m = marks?.first else { return nil }
        let first = m.areasOfInterest?.first ?? m.name ?? m.thoroughfare
        let town = m.subLocality == nil ? m.locality : (m.locality ?? m.subLocality)
        return [first, town].compactMap { $0 }.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }
            .joined(separator: ", ")
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let s = manager.authorizationStatus
        Task { @MainActor in
            self.status = s
            if self.watching { self.watch(true) }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let l = locations.last else { return }
        Task { @MainActor in self.latest = l }
    }
}

import Foundation
import CoreLocation
import Combine

final class LocationService: NSObject, ObservableObject {
    private let manager = CLLocationManager()

    @Published var coordinate: CLLocationCoordinate2D?
    @Published var heading: Double = 0
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private var smoothed: Double = 0
    private var hasFirstHeading = false
    private let alpha: Double = 0.15

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.headingFilter = 1
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    private func start() {
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
    }
}

extension LocationService: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            start()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        coordinate = locations.last?.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        guard newHeading.trueHeading >= 0 else { return }
        if !hasFirstHeading {
            smoothed = newHeading.trueHeading
            hasFirstHeading = true
        } else {
            // low-pass filter to reduce jitter
            var diff = newHeading.trueHeading - smoothed
            if diff > 180 { diff -= 360 }
            if diff < -180 { diff += 360 }
            smoothed = (smoothed + alpha * diff).truncatingRemainder(dividingBy: 360)
            if smoothed < 0 { smoothed += 360 }
        }
        heading = smoothed
    }
}

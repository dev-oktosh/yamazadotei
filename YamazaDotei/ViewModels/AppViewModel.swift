import Foundation
import CoreLocation
import Combine

struct MountainCandidate: Identifiable {
    let mountain: Mountain
    let distanceKm: Double
    let bearing: Double
    var id: Int { mountain.id }
}

@MainActor
final class AppViewModel: ObservableObject {

    @Published var candidates: [MountainCandidate] = []
    @Published var searchText: String = ""
    @Published var searchResults: [Mountain] = []

    // persisted via AppStorage in SettingsView; read here each update
    private var toleranceDegrees: Double {
        UserDefaults.standard.double(forKey: "toleranceDegrees").nonZero ?? 3.0
    }

    private let store = MountainStore.shared

    func update(coordinate: CLLocationCoordinate2D, heading: Double) {
        let tol = toleranceDegrees
        candidates = store.mountains.compactMap { mountain in
            let target = CLLocationCoordinate2D(latitude: mountain.lat, longitude: mountain.lng)
            let bearing = GeoCalculator.bearing(from: coordinate, to: target)
            guard GeoCalculator.angleDiff(heading, bearing) <= tol else { return nil }
            let distance = GeoCalculator.distanceKm(from: coordinate, to: target)
            return MountainCandidate(mountain: mountain, distanceKm: distance, bearing: bearing)
        }.sorted { $0.distanceKm < $1.distanceKm }
    }

    func search() {
        let q = searchText.lowercased()
        guard !q.isEmpty else { searchResults = []; return }
        searchResults = store.mountains.filter {
            $0.name.contains(searchText) || $0.kana.contains(q)
        }
    }
}

private extension Double {
    var nonZero: Double? { self == 0 ? nil : self }
}

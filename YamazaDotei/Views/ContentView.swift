import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var location = LocationService()
    @StateObject private var viewModel = AppViewModel()
    @ObservedObject private var purchase = PurchaseService.shared

    @State private var selectedCandidate: MountainCandidate?
    @State private var focusCoordinate: CLLocationCoordinate2D?
    @State private var showSettings = false

    private var candidateIDs: Set<Int> {
        Set(viewModel.candidates.map { $0.mountain.id })
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            MapView(
                userCoordinate: location.coordinate,
                heading: location.heading,
                mountains: MountainStore.shared.mountains,
                candidates: candidateIDs,
                focusCoordinate: focusCoordinate,
                onTapMountain: { selectedCandidate = $0 }
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // search bar + settings button
                HStack(spacing: 8) {
                    SearchBar(
                        text: $viewModel.searchText,
                        onSearch: viewModel.search,
                        onReset: {
                            focusCoordinate = location.coordinate
                            viewModel.searchText = ""
                        }
                    )
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(.white)
                            .padding(9)
                            .background(Color.secondary.opacity(0.8))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // search results dropdown
                if !viewModel.searchResults.isEmpty {
                    SearchResultsView(results: viewModel.searchResults) { mountain in
                        focusCoordinate = CLLocationCoordinate2D(latitude: mountain.lat, longitude: mountain.lng)
                        viewModel.searchText = ""
                    }
                    .padding(.top, 4)
                }

                Spacer()

                // AdMob banner
                if !purchase.isAdFree {
                    AdBannerView()
                        .frame(height: 50)
                }

                // bottom candidate sheet
                BottomSheetView(
                    candidates: viewModel.candidates,
                    heading: location.heading,
                    onSelect: { selectedCandidate = $0 }
                )
                .frame(maxHeight: 220)
            }
        }
        .sheet(item: $selectedCandidate) { candidate in
            MountainDetailSheet(candidate: candidate) {
                focusCoordinate = CLLocationCoordinate2D(
                    latitude: candidate.mountain.lat,
                    longitude: candidate.mountain.lng
                )
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onAppear {
            location.requestPermission()
        }
        .onChange(of: location.coordinate) { coord in
            guard let coord else { return }
            viewModel.update(coordinate: coord, heading: location.heading)
        }
        .onChange(of: location.heading) { heading in
            guard let coord = location.coordinate else { return }
            viewModel.update(coordinate: coord, heading: heading)
        }
        .onChange(of: focusCoordinate) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                focusCoordinate = nil
            }
        }
    }
}

import SwiftUI

struct MountainDetailSheet: View {
    let candidate: MountainCandidate
    var onShowOnMap: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                titleSection
                Divider()
                detailGrid
                Spacer()
                showOnMapButton
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(candidate.mountain.name)
                .font(.title2.weight(.bold))
            Text(candidate.mountain.kana)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var detailGrid: some View {
        VStack(spacing: 0) {
            detailRow("標高", "\(candidate.mountain.elev) m")
            Divider().padding(.leading)
            detailRow("距離", String(format: "%.1f km", candidate.distanceKm))
            Divider().padding(.leading)
            detailRow("方位", GeoCalculator.cardinalLabel(candidate.bearing))
            Divider().padding(.leading)
            detailRow("都道府県", candidate.mountain.pref)
            Divider().padding(.leading)
            detailRow("ランク", candidate.mountain.rankLabel)
        }
        .padding(.horizontal)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 56, alignment: .leading)
            Text(value)
                .font(.subheadline.weight(.medium))
            Spacer()
        }
        .padding(.vertical, 13)
    }

    private var showOnMapButton: some View {
        Button {
            dismiss()
            onShowOnMap?()
        } label: {
            Text("地図で見る")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .padding()
    }
}

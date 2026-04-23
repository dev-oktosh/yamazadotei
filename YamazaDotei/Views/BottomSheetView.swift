import SwiftUI

struct BottomSheetView: View {
    let candidates: [MountainCandidate]
    let heading: Double
    let onSelect: (MountainCandidate) -> Void

    var body: some View {
        VStack(spacing: 0) {
            handle
            header
            Divider()
            content
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var handle: some View {
        Capsule()
            .fill(Color.secondary.opacity(0.4))
            .frame(width: 36, height: 4)
            .padding(.top, 8)
            .padding(.bottom, 4)
    }

    private var header: some View {
        HStack {
            Text(candidates.isEmpty ? "候補の山なし" : "候補の山  \(candidates.count)件")
                .font(.subheadline.weight(.semibold))
            Spacer()
            Text(String(format: "方位: %.0f°", heading))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private var content: some View {
        if candidates.isEmpty {
            Text("方位線（±3°）付近に山がありません")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding()
        } else {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(candidates) { candidate in
                        CandidateRow(candidate: candidate)
                            .contentShape(Rectangle())
                            .onTapGesture { onSelect(candidate) }
                        Divider().padding(.leading, 16)
                    }
                }
            }
        }
    }
}

// MARK: - Row

private struct CandidateRow: View {
    let candidate: MountainCandidate

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 2) {
                Text(candidate.mountain.name)
                    .font(.subheadline.weight(.medium))
                Text(candidate.mountain.kana)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.1f km", candidate.distanceKm))
                    .font(.subheadline)
                Text(GeoCalculator.cardinalLabel(candidate.bearing))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
}

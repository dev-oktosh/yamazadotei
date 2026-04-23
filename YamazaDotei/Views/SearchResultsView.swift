import SwiftUI

struct SearchResultsView: View {
    let results: [Mountain]
    let onSelect: (Mountain) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(results.prefix(6)) { mountain in
                Button {
                    onSelect(mountain)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mountain.name)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)
                            Text("\(mountain.elev) m  ·  \(mountain.rankLabel)  ·  \(mountain.pref)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                Divider().padding(.leading)
            }
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .padding(.horizontal)
    }
}

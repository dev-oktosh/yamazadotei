import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    let onSearch: () -> Void
    let onReset: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("山を検索...", text: $text)
                    .onChange(of: text) { _ in onSearch() }
                    .submitLabel(.search)
                if !text.isEmpty {
                    Button { text = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            Button(action: onReset) {
                Image(systemName: "location.fill")
                    .foregroundStyle(.white)
                    .padding(9)
                    .background(Color.accentColor)
                    .clipShape(Circle())
            }
        }
    }
}

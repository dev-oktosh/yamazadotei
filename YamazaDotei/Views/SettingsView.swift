import SwiftUI

struct SettingsView: View {
    @ObservedObject private var purchase = PurchaseService.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                // 広告セクション
                Section("広告") {
                    if purchase.isAdFree {
                        Label("広告は除去済みです", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Button {
                            Task { await purchase.purchase() }
                        } label: {
                            HStack {
                                Label("広告を除去する", systemImage: "xmark.circle")
                                Spacer()
                                if purchase.isLoading {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled(purchase.isLoading)

                        Button("購入を復元") {
                            Task { await purchase.restore() }
                        }
                        .disabled(purchase.isLoading)
                    }
                }

                // アプリ情報セクション
                Section("このアプリについて") {
                    LabeledContent("バージョン", value: appVersion)
                    LabeledContent("収録データ", value: "三百名山（300座）")
                    LabeledContent("動作モード", value: "完全オフライン")
                }

                // 許容角度設定
                Section("同定設定") {
                    NavigationLink("許容角度（現在: 3°）") {
                        ToleranceSettingsView()
                    }
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
    }
}

// MARK: - Tolerance Settings

private struct ToleranceSettingsView: View {
    @AppStorage("toleranceDegrees") private var tolerance: Double = 3.0

    private let options: [Double] = [1, 2, 3, 5, 7, 10]

    var body: some View {
        List {
            Section {
                ForEach(options, id: \.self) { deg in
                    Button {
                        tolerance = deg
                    } label: {
                        HStack {
                            Text(String(format: "%.0f°", deg))
                            Spacer()
                            if tolerance == deg {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.accentColor)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
            } footer: {
                Text("値が小さいほど厳密に一致した山のみ表示されます。山が密集する地域では 3〜5° を推奨します。")
            }
        }
        .navigationTitle("許容角度")
    }
}

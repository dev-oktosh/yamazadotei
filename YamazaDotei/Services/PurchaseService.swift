import Foundation
import StoreKit

@MainActor
final class PurchaseService: ObservableObject {

    static let shared = PurchaseService()

    private let productID = "com.yourapp.removeads" // replace with your App Store product ID

    @Published private(set) var isAdFree = false
    @Published private(set) var isLoading = false

    private init() {
        Task { await refresh() }
        Task { await listenForTransactions() }
    }

    func purchase() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let products = try await Product.products(for: [productID])
            guard let product = products.first else { return }
            let result = try await product.purchase()
            if case .success(let verification) = result,
               case .verified(let tx) = verification {
                await tx.finish()
                isAdFree = true
            }
        } catch {
            // purchase cancelled or failed — no action needed
        }
    }

    func restore() async {
        isLoading = true
        defer { isLoading = false }
        try? await AppStore.sync()
        await refresh()
    }

    private func refresh() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let tx) = result, tx.productID == productID {
                isAdFree = true
                return
            }
        }
        isAdFree = false
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let tx) = result, tx.productID == productID {
                await tx.finish()
                isAdFree = true
            }
        }
    }
}

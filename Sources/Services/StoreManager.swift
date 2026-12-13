import Foundation
import StoreKit

@MainActor
public final class StoreManager: ObservableObject {
    public static let shared = StoreManager()

    public static let proLifetimeProductID = "com.qgg.valuescalc.pro.lifetime"

    @Published public private(set) var isPro: Bool = false
    @Published public private(set) var proProduct: Product? = nil
    @Published public var isPurchasing: Bool = false
    @Published public var errorMessage: String? = nil

    private var transactionListener: Task<Void, Error>? = nil

    public init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedStatus()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    public func loadProducts() async {
        do {
            let products = try await Product.products(for: [Self.proLifetimeProductID])
            self.proProduct = products.first(where: { $0.id == Self.proLifetimeProductID })
        } catch {
            self.errorMessage = "加载内购商品失败：\(error.localizedDescription)"
        }
    }

    public func purchasePro() async -> Bool {
        guard let product = proProduct else {
            await loadProducts()
            guard let retryProduct = proProduct else {
                self.errorMessage = "未能找到终身版商品信息"
                return false
            }
            return await executePurchase(retryProduct)
        }
        return await executePurchase(product)
    }

    private func executePurchase(_ product: Product) async -> Bool {
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                self.isPro = true
                return true
            case .userCancelled:
                return false
            case .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            self.errorMessage = "购买失败：\(error.localizedDescription)"
            return false
        }
    }

    public func restorePurchases() async {
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            try await AppStore.sync()
            await updatePurchasedStatus()
        } catch {
            self.errorMessage = "恢复购买失败：\(error.localizedDescription)"
        }
    }

    public func updatePurchasedStatus() async {
        var purchased = false
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                if transaction.productID == Self.proLifetimeProductID {
                    purchased = true
                    break
                }
            } catch {
                continue
            }
        }
        self.isPro = purchased
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await transaction.finish()
                    await self.updatePurchasedStatus()
                } catch {
                    continue
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }
}

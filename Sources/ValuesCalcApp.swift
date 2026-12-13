import SwiftUI

@main
struct ValuesCalcApp: App {
    @StateObject private var currencyService = CurrencyService()
    @StateObject private var unitStore = UnitStore()
    @StateObject private var storeManager = StoreManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(currencyService)
                .environmentObject(unitStore)
                .environmentObject(storeManager)
                .tint(.orange)
        }
    }
}

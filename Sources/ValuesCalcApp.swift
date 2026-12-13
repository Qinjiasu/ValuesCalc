import SwiftUI

@main
struct ValuesCalcApp: App {
    @StateObject private var rateService = ExchangeRateService()
    @StateObject private var storeManager = StoreManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(rateService)
                .environmentObject(storeManager)
                .tint(.orange)
        }
    }
}

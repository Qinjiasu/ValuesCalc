import Foundation
import Combine

@MainActor
public final class ExchangeRateService: ObservableObject {
    @Published public var ratesPerUSD: [String: Double] = [
        "USD": 1.0,
        "CNY": 6.70,
        "HKD": 7.83,
        "EUR": 0.926,
        "JPY": 161.3,
        "GBP": 0.774,
        "TWD": 33.07,
        "KRW": 1325.5,
        "SGD": 1.296,
        "USDT": 1.0,
        "USDC": 1.0,
        "BTC": 1.0 / 48240.0,
        "ETH": 1.0 / 1488.0,
        "SOL": 1.0 / 58.0,
        "OKB": 1.0 / 86.2,
        "BNB": 1.0 / 590.0,
        "DOGE": 1.0 / 0.14,
        "SUI": 1.0 / 1.5,
        "TON": 1.0 / 5.2
    ]

    @Published public var lastUpdated: Date? = nil
    @Published public var isLoading: Bool = false
    @Published public var statusMessage: String = "正在加载汇率…"

    public init() {
        Task {
            await fetchRates()
        }
    }

    public func fetchRates() async {
        isLoading = true
        statusMessage = "正在更新汇率…"

        var updated = ratesPerUSD

        // 1. Fetch Fiat rates from open.er-api.com
        if let fiatURL = URL(string: "https://open.er-api.com/v6/latest/USD") {
            do {
                let (data, _) = try await URLSession.shared.data(from: fiatURL)
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let rates = json["rates"] as? [String: Any] {
                    for key in ["CNY", "HKD", "EUR", "JPY", "GBP", "TWD", "KRW", "SGD"] {
                        if let val = rates[key] as? Double, val > 0 {
                            updated[key] = val
                        } else if let num = rates[key] as? NSNumber {
                            updated[key] = num.doubleValue
                        }
                    }
                }
            } catch {
                // Ignore network errors, keep fallback
            }
        }

        // 2. Fetch Crypto rates from CoinGecko
        let cgMap: [String: String] = [
            "bitcoin": "BTC",
            "ethereum": "ETH",
            "solana": "SOL",
            "okb": "OKB",
            "tether": "USDT",
            "usd-coin": "USDC",
            "binancecoin": "BNB",
            "dogecoin": "DOGE",
            "sui": "SUI",
            "the-open-network": "TON"
        ]
        let ids = cgMap.keys.joined(separator: ",")
        if let cgURL = URL(string: "https://api.coingecko.com/api/v3/simple/price?ids=\(ids)&vs_currencies=usd") {
            do {
                let (data, _) = try await URLSession.shared.data(from: cgURL)
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] {
                    for (cgId, sym) in cgMap {
                        if let usdPrice = json[cgId]?["usd"] as? Double, usdPrice > 0 {
                            updated[sym] = 1.0 / usdPrice
                        } else if let num = json[cgId]?["usd"] as? NSNumber, num.doubleValue > 0 {
                            updated[sym] = 1.0 / num.doubleValue
                        }
                    }
                }
            } catch {
                // Ignore network errors, keep fallback
            }
        }

        self.ratesPerUSD = updated
        self.lastUpdated = Date()
        self.isLoading = false
        self.statusMessage = "实时汇率已更新"
    }

    public func convert(amount: Double, from fromCode: String, to toCode: String) -> Double? {
        guard let fromRate = ratesPerUSD[fromCode], fromRate > 0,
              let toRate = ratesPerUSD[toCode], toRate > 0 else {
            return nil
        }
        let usd = amount / fromRate
        return usd * toRate
    }
}

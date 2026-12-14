import Foundation
import Combine

public struct TokenQuote: Identifiable, Hashable, Sendable {
    public let id: String
    public let symbol: String
    public let name: String
    public let usdPrice: Double

    public init(id: String, symbol: String, name: String, usdPrice: Double) {
        self.id = id
        self.symbol = symbol
        self.name = name
        self.usdPrice = usdPrice
    }
}

public enum CurrencyServiceError: LocalizedError {
    case emptyQuery
    case noResults
    case badResponse

    public var errorDescription: String? {
        switch self {
        case .emptyQuery: return "请输入代币符号或名称"
        case .noResults: return "未找到该代币，请换个关键词试试"
        case .badResponse: return "行情接口返回异常，请稍后再试"
        }
    }
}

@MainActor
public final class CurrencyService: ObservableObject {
    @Published public private(set) var ratesPerUSD: [String: Double] = CurrencyService.fallbackRates
    @Published public private(set) var lastUpdated: Date? = nil
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var isOffline: Bool = false
    @Published public private(set) var statusMessage: String = "正在加载汇率…"

    /// 1 USD 等于多少该单位。
    public static let fallbackRates: [String: Double] = [
        "USD": 1.0,
        "CNY": 6.70,
        "HKD": 7.83,
        "TWD": 33.07,
        "JPY": 161.3,
        "KRW": 1325.5,
        "EUR": 0.926,
        "GBP": 0.774,
        "SGD": 1.296,
        "TRY": 34.8,
        "AED": 3.6725,
        "THB": 34.5,
        "AUD": 1.54,
        "CAD": 1.40,
        "VND": 25400.0,
        "USDT": 1.0,
        "USDC": 1.0,
        "BTC": 1.0 / 48240.0,
        "ETH": 1.0 / 1488.0,
        "SOL": 1.0 / 58.0,
        "BNB": 1.0 / 590.0,
        "OKB": 1.0 / 86.2,
        "DOGE": 1.0 / 0.14,
        "SUI": 1.0 / 1.5,
        "TON": 1.0 / 5.2
    ]

    /// CoinGecko 内置币种映射。
    private static let coinGeckoIDs: [String: String] = [
        "bitcoin": "BTC",
        "ethereum": "ETH",
        "solana": "SOL",
        "binancecoin": "BNB",
        "okb": "OKB",
        "tether": "USDT",
        "usd-coin": "USDC",
        "dogecoin": "DOGE",
        "sui": "SUI",
        "the-open-network": "TON"
    ]

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Rates

    public func fetchRates() async {
        guard !isLoading else { return }
        isLoading = true
        statusMessage = "正在更新汇率…"

        var updated = ratesPerUSD
        async let fiatTask = fetchFiatRatesWithFallback()
        async let cryptoTask = fetchCryptoRatesWithFallback()

        let fiatResponse = await fiatTask
        let cryptoResponse = await cryptoTask

        var fiatOK = false
        var cryptoOK = false

        if let fiatResponse, !fiatResponse.isEmpty {
            for (code, value) in fiatResponse where value > 0 {
                updated[code.uppercased()] = value
            }
            fiatOK = true
        }

        if let cryptoResponse, !cryptoResponse.isEmpty {
            for (symbol, usdPrice) in cryptoResponse where usdPrice > 0 {
                updated[symbol.uppercased()] = 1.0 / usdPrice
            }
            cryptoOK = true
        }

        self.ratesPerUSD = updated
        self.lastUpdated = Date()
        self.isLoading = false
        self.isOffline = !(fiatOK || cryptoOK)
        self.statusMessage = self.isOffline ? "离线：正在使用内置汇率" : "实时汇率已更新"
    }

    /// 实物与自定义单位按固定美元单价写入汇率表（1 单位 = usdPrice 美元）。
    public func applyFixedPrices(_ units: [UnitItem]) {
        var updated = ratesPerUSD
        for unit in units {
            if let price = unit.usdPrice, price > 0 {
                updated[unit.code] = 1.0 / price
            }
        }
        self.ratesPerUSD = updated
    }

    public func hasRate(_ code: String) -> Bool {
        guard let rate = ratesPerUSD[code.uppercased()] else { return false }
        return rate > 0
    }

    public func convert(amount: Double, from fromCode: String, to toCode: String) -> Double? {
        guard let fromRate = ratesPerUSD[fromCode], fromRate > 0,
              let toRate = ratesPerUSD[toCode], toRate > 0 else {
            return nil
        }
        let usd = amount / fromRate
        return usd * toRate
    }

    private func fetchData(from url: URL, timeout: TimeInterval = 8) async throws -> Data {
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw CurrencyServiceError.badResponse
        }
        return data
    }

    private func fetchFiatRatesWithFallback() async -> [String: Double]? {
        if let rates = try? await fetchFiatRates(), !rates.isEmpty {
            return rates
        }
        if let rates = try? await fetchJsDelivrRates(), !rates.isEmpty {
            return rates
        }
        return nil
    }

    private func fetchCryptoRatesWithFallback() async -> [String: Double]? {
        if let prices = try? await fetchSimplePrices(ids: Array(Self.coinGeckoIDs.keys)), !prices.isEmpty {
            var mapped: [String: Double] = [:]
            for (id, usdPrice) in prices where usdPrice > 0 {
                if let symbol = Self.coinGeckoIDs[id] {
                    mapped[symbol] = usdPrice
                }
            }
            if !mapped.isEmpty { return mapped }
        }
        if let okx = try? await fetchOKXSpotPrices(), !okx.isEmpty {
            return okx
        }
        if let jsd = try? await fetchJsDelivrRates() {
            var mapped: [String: Double] = [:]
            for symbol in Self.coinGeckoIDs.values {
                if let perUSD = jsd[symbol.lowercased()], perUSD > 0 {
                    mapped[symbol] = 1.0 / perUSD
                }
            }
            if !mapped.isEmpty { return mapped }
        }
        return nil
    }

    private func fetchFiatRates() async throws -> [String: Double] {
        guard let url = URL(string: "https://open.er-api.com/v6/latest/USD") else {
            throw CurrencyServiceError.badResponse
        }
        let data = try await fetchData(from: url)
        let envelope = try JSONDecoder().decode(FiatRateEnvelope.self, from: data)
        return envelope.rates
    }

    private func fetchJsDelivrRates() async throws -> [String: Double] {
        guard let url = URL(string: "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/usd.json") else {
            throw CurrencyServiceError.badResponse
        }
        let data = try await fetchData(from: url)
        let envelope = try JSONDecoder().decode(JsDelivrRateEnvelope.self, from: data)
        return envelope.usd
    }

    private func fetchOKXSpotPrices() async throws -> [String: Double] {
        guard let url = URL(string: "https://www.okx.com/api/v5/market/tickers?instType=SPOT") else {
            throw CurrencyServiceError.badResponse
        }
        let data = try await fetchData(from: url)
        let envelope = try JSONDecoder().decode(OKXTickerEnvelope.self, from: data)
        let wanted = Set(Self.coinGeckoIDs.values)
        var prices: [String: Double] = ["USDT": 1.0, "USDC": 1.0]
        for item in envelope.data {
            let parts = item.instId.split(separator: "-")
            guard parts.count == 2, parts[1] == "USDT" else { continue }
            let symbol = String(parts[0])
            if wanted.contains(symbol), let px = Double(item.last), px > 0 {
                prices[symbol] = px
            }
        }
        return prices
    }

    private func fetchSimplePrices(ids: [String]) async throws -> [String: Double] {
        guard !ids.isEmpty else { throw CurrencyServiceError.badResponse }
        var components = URLComponents(string: "https://api.coingecko.com/api/v3/simple/price")
        components?.queryItems = [
            URLQueryItem(name: "ids", value: ids.joined(separator: ",")),
            URLQueryItem(name: "vs_currencies", value: "usd")
        ]
        guard let url = components?.url else { throw CurrencyServiceError.badResponse }
        let (data, _) = try await session.data(from: url)
        let decoded = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        var prices: [String: Double] = [:]
        for (id, quotes) in decoded {
            if let usd = quotes["usd"] {
                prices[id] = usd
            }
        }
        return prices
    }

    // MARK: - Token search

    public func searchTokens(_ query: String) async throws -> [TokenQuote] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CurrencyServiceError.emptyQuery }

        var components = URLComponents(string: "https://api.coingecko.com/api/v3/search")
        components?.queryItems = [URLQueryItem(name: "query", value: trimmed)]
        guard let url = components?.url else { throw CurrencyServiceError.badResponse }

        let (data, _) = try await session.data(from: url)
        let envelope = try JSONDecoder().decode(TokenSearchEnvelope.self, from: data)
        let coins = Array(envelope.coins.prefix(8))
        guard !coins.isEmpty else { throw CurrencyServiceError.noResults }

        let prices = try await fetchSimplePrices(ids: coins.map(\.id))
        let quotes = coins.compactMap { coin -> TokenQuote? in
            guard let price = prices[coin.id], price > 0 else { return nil }
            return TokenQuote(
                id: coin.id,
                symbol: coin.symbol.uppercased(),
                name: coin.name,
                usdPrice: price
            )
        }
        guard !quotes.isEmpty else { throw CurrencyServiceError.noResults }
        return quotes
    }

    /// 把搜索到的代币登记为可用单位并写入实时价。
    public func unit(from quote: TokenQuote) -> UnitItem {
        let decimals: Int
        if quote.usdPrice < 0.01 {
            decimals = 6
        } else if quote.usdPrice < 1 {
            decimals = 4
        } else {
            decimals = 2
        }
        return UnitItem(
            code: quote.symbol,
            name: quote.name,
            category: .crypto,
            tag: String(quote.symbol.prefix(1)),
            colorHex: "#F59E0B",
            decimalPlaces: decimals,
            usdPrice: quote.usdPrice,
            isCustom: true
        )
    }
}

private struct FiatRateEnvelope: Decodable {
    let rates: [String: Double]
}

private struct JsDelivrRateEnvelope: Decodable {
    let usd: [String: Double]
}

private struct OKXTickerEnvelope: Decodable {
    struct Item: Decodable {
        let instId: String
        let last: String
    }
    let data: [Item]
}

private struct TokenSearchEnvelope: Decodable {
    struct Coin: Decodable {
        let id: String
        let symbol: String
        let name: String
    }
    let coins: [Coin]
}

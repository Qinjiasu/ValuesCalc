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
        try await Self.fetchSimplePrices(ids: ids, session: session)
    }

    // MARK: - Token search

    /// CoinGecko 与 OKX 现货并行搜；国内网络下 CoinGecko 常超时或被限流（429），
    /// 任一返回就出结果，两边都连不上才算接口异常。
    public func searchTokens(_ query: String) async throws -> [TokenQuote] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw CurrencyServiceError.emptyQuery }

        let session = self.session
        async let coinGeckoQuotes = Self.coinGeckoTokenSearch(trimmed, session: session)
        async let okxQuotes = Self.okxTokenSearch(trimmed, session: session)
        let (cg, okx) = await (coinGeckoQuotes, okxQuotes)

        // 合并去重：同符号先取 CoinGecko（有全名、按市值排序），再用 OKX 补齐
        var merged: [TokenQuote] = []
        var seen = Set<String>()
        for quote in (cg ?? []) + (okx ?? []) where !seen.contains(quote.symbol) {
            seen.insert(quote.symbol)
            merged.append(quote)
        }

        let needle = trimmed.uppercased()
        func rank(_ quote: TokenQuote) -> Int {
            if quote.symbol == needle { return 0 }
            if quote.symbol.hasPrefix(needle) { return 1 }
            return 2
        }
        merged = merged.enumerated()
            .sorted { lhs, rhs in
                let l = rank(lhs.element), r = rank(rhs.element)
                return l == r ? lhs.offset < rhs.offset : l < r
            }
            .map(\.element)

        guard !merged.isEmpty else {
            if cg == nil && okx == nil {
                throw CurrencyServiceError.badResponse
            }
            throw CurrencyServiceError.noResults
        }
        return Array(merged.prefix(8))
    }

    /// CoinGecko 搜索：先按符号命中度重排，再去查美元价。返回 nil 表示这一路失败。
    nonisolated private static func coinGeckoTokenSearch(_ query: String, session: URLSession) async -> [TokenQuote]? {
        var components = URLComponents(string: "https://api.coingecko.com/api/v3/search")
        components?.queryItems = [URLQueryItem(name: "query", value: query)]
        guard let url = components?.url else { return nil }

        var request = URLRequest(url: url, timeoutInterval: 5)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        guard let (data, response) = try? await session.data(for: request),
              let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode),
              let envelope = try? JSONDecoder().decode(TokenSearchEnvelope.self, from: data) else {
            return nil
        }

        let needle = query.lowercased()
        let ranked = envelope.coins.prefix(8).enumerated()
            .sorted { lhs, rhs in
                let l = coinMatchRank(lhs.element, needle), r = coinMatchRank(rhs.element, needle)
                return l == r ? lhs.offset < rhs.offset : l < r
            }
            .map(\.element)
        guard !ranked.isEmpty else { return [] }

        guard let prices = try? await fetchSimplePrices(ids: ranked.map(\.id), session: session) else {
            return nil
        }
        let quotes = ranked.compactMap { coin -> TokenQuote? in
            guard let price = prices[coin.id], price > 0 else { return nil }
            return TokenQuote(id: coin.id, symbol: coin.symbol.uppercased(), name: coin.name, usdPrice: price)
        }
        return quotes
    }

    nonisolated private static func coinMatchRank(_ coin: TokenSearchEnvelope.Coin, _ needle: String) -> Int {
        let symbol = coin.symbol.lowercased()
        let name = coin.name.lowercased()
        if symbol == needle { return 0 }
        if symbol.hasPrefix(needle) { return 1 }
        if name.hasPrefix(needle) { return 2 }
        return 3
    }

    /// OKX 公共现货行情兜底：instId 形如 BTC-USDT，取 USDT/USDC 计价的最后成交价。
    /// 返回 nil 表示这一路失败；返回空数组表示这一路能访问但没有匹配的币。
    nonisolated private static func okxTokenSearch(_ query: String, session: URLSession) async -> [TokenQuote]? {
        let needle = query.uppercased().replacingOccurrences(of: " ", with: "")
        guard !needle.isEmpty,
              let url = URL(string: "https://www.okx.com/api/v5/market/tickers?instType=SPOT") else {
            return nil
        }
        var request = URLRequest(url: url, timeoutInterval: 6)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        guard let (data, response) = try? await session.data(for: request),
              let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode),
              let envelope = try? JSONDecoder().decode(OKXTickerEnvelope.self, from: data) else {
            return nil
        }

        var best: [String: (rank: Int, price: Double, isUSDT: Bool)] = [:]
        for item in envelope.data {
            let parts = item.instId.split(separator: "-", omittingEmptySubsequences: true)
            guard parts.count == 2 else { continue }
            let quote = String(parts[1]).uppercased()
            guard quote == "USDT" || quote == "USDC" else { continue }
            let symbol = String(parts[0]).uppercased()
            guard symbol.contains(needle), let price = Double(item.last), price > 0 else { continue }

            let rank = symbol == needle ? 0 : (symbol.hasPrefix(needle) ? 1 : 2)
            if let existing = best[symbol] {
                let mergedRank = min(existing.rank, rank)
                // USDT 是本位报价，优先于 USDC
                if existing.isUSDT {
                    best[symbol] = (mergedRank, existing.price, true)
                } else {
                    best[symbol] = (mergedRank, price, quote == "USDT")
                }
            } else {
                best[symbol] = (rank, price, quote == "USDT")
            }
        }

        let ordered = best.sorted { lhs, rhs in
            if lhs.value.rank != rhs.value.rank { return lhs.value.rank < rhs.value.rank }
            if lhs.key.count != rhs.key.count { return lhs.key.count < rhs.key.count }
            return lhs.key < rhs.key
        }
        return ordered.prefix(8).map { entry in
            TokenQuote(
                id: "okx-" + entry.key,
                symbol: entry.key,
                name: entry.key + " · OKX 现货",
                usdPrice: entry.value.price
            )
        }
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

private extension CurrencyService {
    /// 静态版本，供并行搜价的非隔离方法复用。
    nonisolated static func fetchSimplePrices(ids: [String], session: URLSession) async throws -> [String: Double] {
        guard !ids.isEmpty else { throw CurrencyServiceError.badResponse }
        var components = URLComponents(string: "https://api.coingecko.com/api/v3/simple/price")
        components?.queryItems = [
            URLQueryItem(name: "ids", value: ids.joined(separator: ",")),
            URLQueryItem(name: "vs_currencies", value: "usd")
        ]
        guard let url = components?.url else { throw CurrencyServiceError.badResponse }
        var request = URLRequest(url: url, timeoutInterval: 5)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let (data, _) = try await session.data(for: request)
        let decoded = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        var prices: [String: Double] = [:]
        for (id, quotes) in decoded {
            if let usd = quotes["usd"] {
                prices[id] = usd
            }
        }
        return prices
    }
}

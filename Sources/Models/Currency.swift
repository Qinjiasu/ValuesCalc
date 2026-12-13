import SwiftUI

public struct Currency: Identifiable, Hashable, Codable {
    public var id: String { code }
    public let code: String
    public let name: String
    public let tag: String
    public let colorHex: String
    public let decimalPlaces: Int
    public let isCrypto: Bool

    public var color: Color {
        Color(hex: colorHex)
    }

    public static let allCurrencies: [Currency] = [
        Currency(code: "BTC", name: "比特币", tag: "₿", colorHex: "#F7931A", decimalPlaces: 6, isCrypto: true),
        Currency(code: "OKB", name: "OKB", tag: "O", colorHex: "#2D64FF", decimalPlaces: 4, isCrypto: true),
        Currency(code: "ETH", name: "以太坊", tag: "Ξ", colorHex: "#627EEA", decimalPlaces: 5, isCrypto: true),
        Currency(code: "SOL", name: "Solana", tag: "S", colorHex: "#14F195", decimalPlaces: 4, isCrypto: true),
        Currency(code: "BNB", name: "BNB", tag: "B", colorHex: "#F3BA2F", decimalPlaces: 4, isCrypto: true),
        Currency(code: "USDT", name: "泰达币", tag: "₮", colorHex: "#26A17B", decimalPlaces: 2, isCrypto: true),
        Currency(code: "USDC", name: "USDC", tag: "$", colorHex: "#2775CA", decimalPlaces: 2, isCrypto: true),
        Currency(code: "DOGE", name: "狗狗币", tag: "Ð", colorHex: "#C2A633", decimalPlaces: 2, isCrypto: true),
        Currency(code: "SUI", name: "Sui", tag: "S", colorHex: "#4DA2FF", decimalPlaces: 3, isCrypto: true),
        Currency(code: "TON", name: "Toncoin", tag: "T", colorHex: "#0098EA", decimalPlaces: 3, isCrypto: true),
        Currency(code: "USD", name: "美元", tag: "$", colorHex: "#1D4ED8", decimalPlaces: 2, isCrypto: false),
        Currency(code: "CNY", name: "人民币", tag: "¥", colorHex: "#DC2626", decimalPlaces: 2, isCrypto: false),
        Currency(code: "HKD", name: "港币", tag: "HK", colorHex: "#E11D48", decimalPlaces: 2, isCrypto: false),
        Currency(code: "EUR", name: "欧元", tag: "€", colorHex: "#2563EB", decimalPlaces: 2, isCrypto: false),
        Currency(code: "JPY", name: "日元", tag: "¥", colorHex: "#BE123C", decimalPlaces: 0, isCrypto: false),
        Currency(code: "GBP", name: "英镑", tag: "£", colorHex: "#4338CA", decimalPlaces: 2, isCrypto: false),
        Currency(code: "TWD", name: "新台币", tag: "NT", colorHex: "#0284C7", decimalPlaces: 2, isCrypto: false),
        Currency(code: "KRW", name: "韩元", tag: "₩", colorHex: "#0F766E", decimalPlaces: 0, isCrypto: false),
        Currency(code: "SGD", name: "新加坡元", tag: "S$", colorHex: "#B91C1C", decimalPlaces: 2, isCrypto: false)
    ]

    public static let defaultCodes: [String] = ["BTC", "OKB", "SOL", "BNB", "USD", "CNY"]
    public static let altCodes: [String] = ["BTC", "ETH", "OKB", "USDT", "USD", "HKD"]

    public static func find(_ code: String) -> Currency {
        allCurrencies.first(where: { $0.code == code }) ?? Currency(code: code, name: code, tag: String(code.prefix(1)), colorHex: "#64748B", decimalPlaces: 2, isCrypto: false)
    }
}

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch clean.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 128, 128, 128)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

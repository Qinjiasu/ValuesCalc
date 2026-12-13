import SwiftUI

public enum UnitCategory: String, Codable, CaseIterable, Sendable {
    case crypto
    case fiat
    case item

    public var title: String {
        switch self {
        case .crypto: return "加密货币"
        case .fiat: return "法币"
        case .item: return "实物（三观锚点）"
        }
    }
}

public struct UnitItem: Identifiable, Hashable, Codable, Sendable {
    public let code: String
    public let name: String
    public let label: String?
    public let category: UnitCategory
    public let tag: String
    public let isEmoji: Bool
    public let colorHex: String
    public let decimalPlaces: Int
    public let usdPrice: Double?
    public let isCustom: Bool

    public init(
        code: String,
        name: String,
        label: String? = nil,
        category: UnitCategory,
        tag: String? = nil,
        isEmoji: Bool = false,
        colorHex: String,
        decimalPlaces: Int = 2,
        usdPrice: Double? = nil,
        isCustom: Bool = false
    ) {
        self.code = code
        self.name = name
        self.label = label
        self.category = category
        self.tag = tag ?? String(code.prefix(1))
        self.isEmoji = isEmoji
        self.colorHex = colorHex
        self.decimalPlaces = decimalPlaces
        self.usdPrice = usdPrice
        self.isCustom = isCustom
    }

    public var id: String { code }

    public var displayLabel: String { label ?? code }

    public var color: Color { Color(hex: colorHex) }

    /// 例如 "广式猪脚饭 · $3.5"，用于选择器副标题。
    public var detailText: String {
        guard let usdPrice, usdPrice > 0 else { return name }
        return name + " · " + Self.priceText(usdPrice)
    }

    public static func priceText(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")
        formatter.currencySymbol = "$"
        if value >= 1 {
            formatter.maximumFractionDigits = value >= 1000 ? 0 : 2
            formatter.minimumFractionDigits = 0
        } else {
            formatter.maximumFractionDigits = 4
            formatter.minimumFractionDigits = 0
        }
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
}

public enum UnitCatalog {
    public static let cryptos: [UnitItem] = [
        UnitItem(code: "BTC", name: "比特币", category: .crypto, tag: "₿", colorHex: "#F7931A", decimalPlaces: 6),
        UnitItem(code: "ETH", name: "以太坊", category: .crypto, tag: "Ξ", colorHex: "#627EEA", decimalPlaces: 5),
        UnitItem(code: "SOL", name: "Solana", category: .crypto, tag: "S", colorHex: "#14F195", decimalPlaces: 4),
        UnitItem(code: "BNB", name: "BNB", category: .crypto, tag: "B", colorHex: "#F3BA2F", decimalPlaces: 4),
        UnitItem(code: "OKB", name: "OKB", category: .crypto, tag: "O", colorHex: "#1D4ED8", decimalPlaces: 4),
        UnitItem(code: "USDT", name: "泰达币", category: .crypto, tag: "₮", colorHex: "#26A17B", decimalPlaces: 2),
        UnitItem(code: "USDC", name: "USDC", category: .crypto, tag: "$", colorHex: "#2775CA", decimalPlaces: 2),
        UnitItem(code: "DOGE", name: "狗狗币", category: .crypto, tag: "Ð", colorHex: "#C2A633", decimalPlaces: 2),
        UnitItem(code: "SUI", name: "Sui", category: .crypto, tag: "S", colorHex: "#4DA2FF", decimalPlaces: 3),
        UnitItem(code: "TON", name: "Toncoin", category: .crypto, tag: "T", colorHex: "#0098EA", decimalPlaces: 3)
    ]

    public static let fiats: [UnitItem] = [
        UnitItem(code: "USD", name: "美元", category: .fiat, tag: "🇺🇸", isEmoji: true, colorHex: "#1D4ED8"),
        UnitItem(code: "CNY", name: "人民币", category: .fiat, tag: "🇨🇳", isEmoji: true, colorHex: "#DC2626"),
        UnitItem(code: "TWD", name: "新台币", category: .fiat, tag: "🇹🇼", isEmoji: true, colorHex: "#0284C7"),
        UnitItem(code: "JPY", name: "日元", category: .fiat, tag: "🇯🇵", isEmoji: true, colorHex: "#BE123C", decimalPlaces: 0),
        UnitItem(code: "KRW", name: "韩元", category: .fiat, tag: "🇰🇷", isEmoji: true, colorHex: "#0F766E", decimalPlaces: 0),
        UnitItem(code: "HKD", name: "港币", category: .fiat, tag: "🇭🇰", isEmoji: true, colorHex: "#E11D48"),
        UnitItem(code: "EUR", name: "欧元", category: .fiat, tag: "🇪🇺", isEmoji: true, colorHex: "#2563EB"),
        UnitItem(code: "GBP", name: "英镑", category: .fiat, tag: "🇬🇧", isEmoji: true, colorHex: "#4338CA"),
        UnitItem(code: "SGD", name: "新加坡元", category: .fiat, tag: "🇸🇬", isEmoji: true, colorHex: "#B91C1C")
    ]

    /// 三观趣味锚点：干净、合规、无真人姓名与擦边词，按美元单价换算。
    public static let items: [UnitItem] = [
        UnitItem(code: "ITEM_ZHUJIAO", name: "广式猪脚饭", label: "猪脚饭", category: .item, tag: "🍖", isEmoji: true, colorHex: "#B45309", decimalPlaces: 1, usdPrice: 3.5),
        UnitItem(code: "ITEM_KFC", name: "疯狂星期四", label: "KFC", category: .item, tag: "🍗", isEmoji: true, colorHex: "#DC2626", decimalPlaces: 1, usdPrice: 7.5),
        UnitItem(code: "ITEM_COFFEE", name: "生椰拿铁", label: "瑞幸咖啡", category: .item, tag: "☕", isEmoji: true, colorHex: "#0F766E", decimalPlaces: 1, usdPrice: 2.2),
        UnitItem(code: "ITEM_IPHONE", name: "旗舰手机", label: "iPhone 17 Pro", category: .item, tag: "📱", isEmoji: true, colorHex: "#334155", decimalPlaces: 2, usdPrice: 1199),
        UnitItem(code: "ITEM_MAC", name: "生产力本", label: "MacBook Pro", category: .item, tag: "💻", isEmoji: true, colorHex: "#475569", decimalPlaces: 2, usdPrice: 1999),
        UnitItem(code: "ITEM_SU7", name: "新能源轿跑", label: "小米 SU7", category: .item, tag: "🚗", isEmoji: true, colorHex: "#1D4ED8", decimalPlaces: 3, usdPrice: 32000),
        UnitItem(code: "ITEM_ROLEX", name: "绿水鬼", label: "劳力士", category: .item, tag: "⌚", isEmoji: true, colorHex: "#047857", decimalPlaces: 3, usdPrice: 15000),
        UnitItem(code: "ITEM_HOUSE", name: "一线首付", label: "大平层首付", category: .item, tag: "🏠", isEmoji: true, colorHex: "#7C3AED", decimalPlaces: 4, usdPrice: 150000)
    ]

    public static let builtins: [UnitItem] = cryptos + fiats + items

    public static let defaultRowCodes: [String] = ["BTC", "OKB", "SOL", "BNB", "USD", "CNY"]
    public static let travelRowCodes: [String] = ["BTC", "ETH", "OKB", "USDT", "USD", "HKD"]
    public static let funRowCodes: [String] = ["BTC", "OKB", "USD", "CNY", "ITEM_ZHUJIAO", "ITEM_IPHONE"]

    public static let rowCodeCount = 6

    /// 免费可用的内置单位：两套常用预设 + 全部实物锚点；自定义单位与其他法币属于 Pro。
    public static let freeCodes: Set<String> = Set(defaultRowCodes + travelRowCodes + items.map(\.code))

    public static func builtin(_ code: String) -> UnitItem? {
        builtins.first { $0.code == code }
    }

    public static func placeholder(code: String) -> UnitItem {
        UnitItem(code: code, name: code, category: .fiat, tag: String(code.prefix(1)), colorHex: "#64748B")
    }
}

public extension Color {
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

import Foundation

/// 一种法币的中英文名、拼音与别名，用于「自定义法币」里的即时搜索。
/// 数据段由 scripts/gen_fiat_catalog.py 从 scripts/fiat_catalog.json 生成。
public struct FiatCurrency: Identifiable, Hashable, Sendable {
    public let code: String
    public let zh: String
    public let en: String
    public let pinyin: String
    public let aliases: [String]
    public let flag: String
    public let decimals: Int

    public init(
        code: String,
        zh: String,
        en: String,
        pinyin: String = "",
        aliases: [String] = [],
        flag: String = "",
        decimals: Int = 2
    ) {
        self.code = code
        self.zh = zh
        self.en = en
        self.pinyin = pinyin
        self.aliases = aliases
        self.flag = flag
        self.decimals = decimals
    }

    public var id: String { code }

    /// 选择器里最常用的标签，例如「土耳其里拉 TRY」。
    public var displayName: String { "\(zh) \(code)" }

    /// 转成计价单位：名称用中文名，徽标用国旗。
    public var unitItem: UnitItem {
        UnitItem(
            code: code,
            name: zh,
            label: code,
            category: .fiat,
            tag: flag.isEmpty ? "💱" : flag,
            isEmoji: true,
            colorHex: "#0EA5E9",
            decimalPlaces: decimals,
            isCustom: true
        )
    }

    /// 命中越好数值越小；-1 表示不匹配。
    /// 顺序：代码完全一致 > 代码前缀 > 中文名/别名一致 > 中文名/拼音/别名前缀 > 中文名包含/英文前缀 > 其余包含。
    func matchRank(_ query: String) -> Int? {
        let q = query
        guard !q.isEmpty else { return 0 }
        let code = self.code.lowercased()
        if code == q { return 0 }
        if code.hasPrefix(q) { return 1 }

        let zhName = FiatCatalog.normalize(zh)
        let enName = FiatCatalog.normalize(en)
        let py = FiatCatalog.normalize(pinyin)
        let aliasList = aliases.map { FiatCatalog.normalize($0) }

        if zhName == q || aliasList.contains(q) { return 2 }
        if zhName.hasPrefix(q) || py.hasPrefix(q) || aliasList.contains(where: { $0.hasPrefix(q) }) { return 3 }
        if zhName.contains(q) || enName.hasPrefix(q) { return 4 }
        if py.contains(q) || enName.contains(q) || aliasList.contains(where: { $0.contains(q) }) { return 5 }
        return nil
    }
}

public enum FiatCatalog {
    // >>> BEGIN GENERATED CATALOG
    public static let all: [FiatCurrency] = [
        FiatCurrency(code: "USD", zh: "美元", en: "US Dollar", pinyin: "meiyuan", aliases: ["美金", "美刀", "dollar", "usd", "刀"], flag: "🇺🇸", decimals: 2),
        FiatCurrency(code: "CNY", zh: "人民币", en: "Chinese Yuan", pinyin: "renminbi", aliases: ["元", "块", "rmb", "cny", "人民币元", "人仔"], flag: "🇨🇳", decimals: 2),
        FiatCurrency(code: "HKD", zh: "港币", en: "Hong Kong Dollar", pinyin: "gangbi", aliases: ["港元", "港纸", "hkd"], flag: "🇭🇰", decimals: 2),
        FiatCurrency(code: "MOP", zh: "澳门元", en: "Macanese Pataca", pinyin: "aomenyuan", aliases: ["澳门币", "葡币", "mop", "pataca"], flag: "🇲🇴", decimals: 2),
        FiatCurrency(code: "TWD", zh: "新台币", en: "New Taiwan Dollar", pinyin: "xintaibi", aliases: ["台币", "twd"], flag: "🇹🇼", decimals: 2),
        FiatCurrency(code: "JPY", zh: "日元", en: "Japanese Yen", pinyin: "riyuan", aliases: ["日币", "yen", "jpy"], flag: "🇯🇵", decimals: 0),
        FiatCurrency(code: "KRW", zh: "韩元", en: "Korean Won", pinyin: "hanyuan", aliases: ["韩币", "won", "krw"], flag: "🇰🇷", decimals: 0),
        FiatCurrency(code: "EUR", zh: "欧元", en: "Euro", pinyin: "ouyuan", aliases: ["欧罗", "euro", "eur"], flag: "🇪🇺", decimals: 2),
        FiatCurrency(code: "GBP", zh: "英镑", en: "British Pound", pinyin: "yingbang", aliases: ["英磅", "pound", "gbp", "sterling"], flag: "🇬🇧", decimals: 2),
        FiatCurrency(code: "AUD", zh: "澳元", en: "Australian Dollar", pinyin: "aoyuan", aliases: ["澳大利亚元", "澳币", "澳纸", "aud"], flag: "🇦🇺", decimals: 2),
        FiatCurrency(code: "NZD", zh: "新西兰元", en: "New Zealand Dollar", pinyin: "xinxilan yuan", aliases: ["纽元", "纽币", "nzd"], flag: "🇳🇿", decimals: 2),
        FiatCurrency(code: "CAD", zh: "加元", en: "Canadian Dollar", pinyin: "jiayuan", aliases: ["加拿大元", "加币", "cad"], flag: "🇨🇦", decimals: 2),
        FiatCurrency(code: "SGD", zh: "新加坡元", en: "Singapore Dollar", pinyin: "xinjiapo yuan", aliases: ["新元", "新币", "sgd"], flag: "🇸🇬", decimals: 2),
        FiatCurrency(code: "CHF", zh: "瑞郎", en: "Swiss Franc", pinyin: "ruilang", aliases: ["瑞士法郎", "chf", "franc"], flag: "🇨🇭", decimals: 2),
        FiatCurrency(code: "THB", zh: "泰铢", en: "Thai Baht", pinyin: "taizhu", aliases: ["泰币", "baht", "thb"], flag: "🇹🇭", decimals: 2),
        FiatCurrency(code: "VND", zh: "越南盾", en: "Vietnamese Dong", pinyin: "yuenandun", aliases: ["越盾", "vnd", "dong"], flag: "🇻🇳", decimals: 0),
        FiatCurrency(code: "MYR", zh: "马来西亚林吉特", en: "Malaysian Ringgit", pinyin: "malaixiya linjite", aliases: ["马币", "林吉特", "myr", "ringgit"], flag: "🇲🇾", decimals: 2),
        FiatCurrency(code: "IDR", zh: "印尼盾", en: "Indonesian Rupiah", pinyin: "yinnidun", aliases: ["印尼卢比", "idr", "rupiah"], flag: "🇮🇩", decimals: 0),
        FiatCurrency(code: "PHP", zh: "菲律宾比索", en: "Philippine Peso", pinyin: "feilvbin bisuo", aliases: ["菲币", "比索", "php", "peso"], flag: "🇵🇭", decimals: 2),
        FiatCurrency(code: "INR", zh: "印度卢比", en: "Indian Rupee", pinyin: "yindu lubi", aliases: ["卢比", "inr", "rupee"], flag: "🇮🇳", decimals: 2),
        FiatCurrency(code: "PKR", zh: "巴基斯坦卢比", en: "Pakistani Rupee", pinyin: "bajisitan lubi", aliases: ["pkr"], flag: "🇵🇰", decimals: 2),
        FiatCurrency(code: "BDT", zh: "孟加拉塔卡", en: "Bangladeshi Taka", pinyin: "mengjiala taka", aliases: ["塔卡", "bdt", "taka"], flag: "🇧🇩", decimals: 2),
        FiatCurrency(code: "LKR", zh: "斯里兰卡卢比", en: "Sri Lankan Rupee", pinyin: "sililanka lubi", aliases: ["lkr"], flag: "🇱🇰", decimals: 2),
        FiatCurrency(code: "NPR", zh: "尼泊尔卢比", en: "Nepalese Rupee", pinyin: "niboer lubi", aliases: ["npr"], flag: "🇳🇵", decimals: 2),
        FiatCurrency(code: "MMK", zh: "缅元", en: "Myanmar Kyat", pinyin: "mianyuan", aliases: ["缅甸元", "mmk", "kyat"], flag: "🇲🇲", decimals: 0),
        FiatCurrency(code: "KHR", zh: "柬埔寨瑞尔", en: "Cambodian Riel", pinyin: "jianpuzhai ruier", aliases: ["瑞尔", "khr", "riel"], flag: "🇰🇭", decimals: 0),
        FiatCurrency(code: "LAK", zh: "老挝基普", en: "Lao Kip", pinyin: "laowo jipu", aliases: ["基普", "lak", "kip"], flag: "🇱🇦", decimals: 0),
        FiatCurrency(code: "BND", zh: "文莱元", en: "Brunei Dollar", pinyin: "wenlaiyuan", aliases: ["汶莱元", "bnd"], flag: "🇧🇳", decimals: 2),
        FiatCurrency(code: "TRY", zh: "土耳其里拉", en: "Turkish Lira", pinyin: "tuerqi lila", aliases: ["里拉", "tl", "try", "lira"], flag: "🇹🇷", decimals: 2),
        FiatCurrency(code: "AED", zh: "阿联酋迪拉姆", en: "UAE Dirham", pinyin: "alianqiu dilamu", aliases: ["迪拉姆", "阿联酋", "aed", "dirham", "迪拜"], flag: "🇦🇪", decimals: 2),
        FiatCurrency(code: "SAR", zh: "沙特里亚尔", en: "Saudi Riyal", pinyin: "shate liyaer", aliases: ["里亚尔", "沙币", "sar", "riyal"], flag: "🇸🇦", decimals: 2),
        FiatCurrency(code: "QAR", zh: "卡塔尔里亚尔", en: "Qatari Riyal", pinyin: "kataer liyaer", aliases: ["qar"], flag: "🇶🇦", decimals: 2),
        FiatCurrency(code: "KWD", zh: "科威特第纳尔", en: "Kuwaiti Dinar", pinyin: "keweite dinaer", aliases: ["第纳尔", "kwd", "dinar"], flag: "🇰🇼", decimals: 3),
        FiatCurrency(code: "BHD", zh: "巴林第纳尔", en: "Bahraini Dinar", pinyin: "balin dinaer", aliases: ["bhd"], flag: "🇧🇭", decimals: 3),
        FiatCurrency(code: "OMR", zh: "阿曼里亚尔", en: "Omani Rial", pinyin: "aman liyaer", aliases: ["omr", "rial"], flag: "🇴🇲", decimals: 3),
        FiatCurrency(code: "JOD", zh: "约旦第纳尔", en: "Jordanian Dinar", pinyin: "yuedan dinaer", aliases: ["jod"], flag: "🇯🇴", decimals: 3),
        FiatCurrency(code: "ILS", zh: "以色列谢克尔", en: "Israeli Shekel", pinyin: "yiselie xiekeer", aliases: ["谢克尔", "ils", "shekel"], flag: "🇮🇱", decimals: 2),
        FiatCurrency(code: "LBP", zh: "黎巴嫩镑", en: "Lebanese Pound", pinyin: "libanen bang", aliases: ["lbp"], flag: "🇱🇧", decimals: 0),
        FiatCurrency(code: "IQD", zh: "伊拉克第纳尔", en: "Iraqi Dinar", pinyin: "yilake dinaer", aliases: ["iqd"], flag: "🇮🇶", decimals: 0),
        FiatCurrency(code: "IRR", zh: "伊朗里亚尔", en: "Iranian Rial", pinyin: "yilang liyaer", aliases: ["irr"], flag: "🇮🇷", decimals: 0),
        FiatCurrency(code: "AFN", zh: "阿富汗尼", en: "Afghan Afghani", pinyin: "afuhan ni", aliases: ["afn", "afghani"], flag: "🇦🇫", decimals: 2),
        FiatCurrency(code: "EGP", zh: "埃及镑", en: "Egyptian Pound", pinyin: "aiji bang", aliases: ["埃镑", "egp"], flag: "🇪🇬", decimals: 2),
        FiatCurrency(code: "ZAR", zh: "南非兰特", en: "South African Rand", pinyin: "nanfei lante", aliases: ["兰特", "zar", "rand"], flag: "🇿🇦", decimals: 2),
        FiatCurrency(code: "NGN", zh: "尼日利亚奈拉", en: "Nigerian Naira", pinyin: "niriliya naila", aliases: ["奈拉", "ngn", "naira"], flag: "🇳🇬", decimals: 2),
        FiatCurrency(code: "KES", zh: "肯尼亚先令", en: "Kenyan Shilling", pinyin: "kenniya xianling", aliases: ["kes", "shilling"], flag: "🇰🇪", decimals: 2),
        FiatCurrency(code: "GHS", zh: "加纳塞地", en: "Ghanaian Cedi", pinyin: "jiana saidi", aliases: ["塞地", "ghs", "cedi"], flag: "🇬🇭", decimals: 2),
        FiatCurrency(code: "TZS", zh: "坦桑尼亚先令", en: "Tanzanian Shilling", pinyin: "tansangniya xianling", aliases: ["tzs"], flag: "🇹🇿", decimals: 0),
        FiatCurrency(code: "UGX", zh: "乌干达先令", en: "Ugandan Shilling", pinyin: "wuganda xianling", aliases: ["ugx"], flag: "🇺🇬", decimals: 0),
        FiatCurrency(code: "ETB", zh: "埃塞俄比亚比尔", en: "Ethiopian Birr", pinyin: "aisaiebiya bier", aliases: ["比尔", "etb", "birr"], flag: "🇪🇹", decimals: 2),
        FiatCurrency(code: "MAD", zh: "摩洛哥迪拉姆", en: "Moroccan Dirham", pinyin: "moluoge dilamu", aliases: ["mad"], flag: "🇲🇦", decimals: 2),
        FiatCurrency(code: "TND", zh: "突尼斯第纳尔", en: "Tunisian Dinar", pinyin: "tunisi dinaer", aliases: ["tnd"], flag: "🇹🇳", decimals: 3),
        FiatCurrency(code: "DZD", zh: "阿尔及利亚第纳尔", en: "Algerian Dinar", pinyin: "aerjiliya dinaer", aliases: ["dzd"], flag: "🇩🇿", decimals: 2),
        FiatCurrency(code: "MUR", zh: "毛里求斯卢比", en: "Mauritian Rupee", pinyin: "maoliqiusi lubi", aliases: ["mur"], flag: "🇲🇺", decimals: 2),
        FiatCurrency(code: "RUB", zh: "卢布", en: "Russian Ruble", pinyin: "lubu", aliases: ["俄罗斯卢布", "俄币", "rub", "ruble"], flag: "🇷🇺", decimals: 2),
        FiatCurrency(code: "UAH", zh: "乌克兰格里夫纳", en: "Ukrainian Hryvnia", pinyin: "wukelan gelifuna", aliases: ["格里夫纳", "uah", "hryvnia"], flag: "🇺🇦", decimals: 2),
        FiatCurrency(code: "PLN", zh: "波兰兹罗提", en: "Polish Zloty", pinyin: "bolan ziluoti", aliases: ["兹罗提", "pln", "zloty"], flag: "🇵🇱", decimals: 2),
        FiatCurrency(code: "CZK", zh: "捷克克朗", en: "Czech Koruna", pinyin: "jieke kelang", aliases: ["克朗", "czk", "koruna"], flag: "🇨🇿", decimals: 2),
        FiatCurrency(code: "HUF", zh: "匈牙利福林", en: "Hungarian Forint", pinyin: "xiongyali fulin", aliases: ["福林", "huf", "forint"], flag: "🇭🇺", decimals: 0),
        FiatCurrency(code: "RON", zh: "罗马尼亚列伊", en: "Romanian Leu", pinyin: "luomaniya lieyi", aliases: ["列伊", "ron", "leu"], flag: "🇷🇴", decimals: 2),
        FiatCurrency(code: "BGN", zh: "保加利亚列弗", en: "Bulgarian Lev", pinyin: "baojialiya liefu", aliases: ["列弗", "bgn", "lev"], flag: "🇧🇬", decimals: 2),
        FiatCurrency(code: "RSD", zh: "塞尔维亚第纳尔", en: "Serbian Dinar", pinyin: "saierweiya dinaer", aliases: ["rsd"], flag: "🇷🇸", decimals: 2),
        FiatCurrency(code: "SEK", zh: "瑞典克朗", en: "Swedish Krona", pinyin: "ruidian kelang", aliases: ["sek", "krona"], flag: "🇸🇪", decimals: 2),
        FiatCurrency(code: "NOK", zh: "挪威克朗", en: "Norwegian Krone", pinyin: "nuowei kelang", aliases: ["nok", "krone"], flag: "🇳🇴", decimals: 2),
        FiatCurrency(code: "DKK", zh: "丹麦克朗", en: "Danish Krone", pinyin: "danmai kelang", aliases: ["dkk"], flag: "🇩🇰", decimals: 2),
        FiatCurrency(code: "ISK", zh: "冰岛克朗", en: "Icelandic Krona", pinyin: "bingdao kelang", aliases: ["isk"], flag: "🇮🇸", decimals: 0),
        FiatCurrency(code: "GEL", zh: "格鲁吉亚拉里", en: "Georgian Lari", pinyin: "gelujiya lali", aliases: ["拉里", "gel", "lari"], flag: "🇬🇪", decimals: 2),
        FiatCurrency(code: "AMD", zh: "亚美尼亚德拉姆", en: "Armenian Dram", pinyin: "yameiniya delamu", aliases: ["德拉姆", "amd", "dram"], flag: "🇦🇲", decimals: 2),
        FiatCurrency(code: "AZN", zh: "阿塞拜疆马纳特", en: "Azerbaijani Manat", pinyin: "asaibaijiang manate", aliases: ["马纳特", "azn", "manat"], flag: "🇦🇿", decimals: 2),
        FiatCurrency(code: "KZT", zh: "哈萨克斯坦坚戈", en: "Kazakhstani Tenge", pinyin: "hasakesitan jiange", aliases: ["坚戈", "kzt", "tenge"], flag: "🇰🇿", decimals: 2),
        FiatCurrency(code: "UZS", zh: "乌兹别克斯坦苏姆", en: "Uzbekistani Som", pinyin: "wuzibiekesitan sumu", aliases: ["苏姆", "uzs", "som"], flag: "🇺🇿", decimals: 0),
        FiatCurrency(code: "MNT", zh: "蒙古图格里克", en: "Mongolian Tugrik", pinyin: "menggu tugelike", aliases: ["图格里克", "mnt", "tugrik"], flag: "🇲🇳", decimals: 0),
        FiatCurrency(code: "BRL", zh: "巴西雷亚尔", en: "Brazilian Real", pinyin: "baxi leiyaer", aliases: ["雷亚尔", "brl", "real"], flag: "🇧🇷", decimals: 2),
        FiatCurrency(code: "MXN", zh: "墨西哥比索", en: "Mexican Peso", pinyin: "moxige bisuo", aliases: ["mxn"], flag: "🇲🇽", decimals: 2),
        FiatCurrency(code: "ARS", zh: "阿根廷比索", en: "Argentine Peso", pinyin: "agenting bisuo", aliases: ["ars"], flag: "🇦🇷", decimals: 2),
        FiatCurrency(code: "CLP", zh: "智利比索", en: "Chilean Peso", pinyin: "zhili bisuo", aliases: ["clp"], flag: "🇨🇱", decimals: 0),
        FiatCurrency(code: "COP", zh: "哥伦比亚比索", en: "Colombian Peso", pinyin: "gelunbiya bisuo", aliases: ["cop"], flag: "🇨🇴", decimals: 0),
        FiatCurrency(code: "PEN", zh: "秘鲁索尔", en: "Peruvian Sol", pinyin: "milu suer", aliases: ["索尔", "pen", "sol"], flag: "🇵🇪", decimals: 2),
        FiatCurrency(code: "UYU", zh: "乌拉圭比索", en: "Uruguayan Peso", pinyin: "wulagui bisuo", aliases: ["uyu"], flag: "🇺🇾", decimals: 2),
        FiatCurrency(code: "BOB", zh: "玻利维亚诺", en: "Bolivian Boliviano", pinyin: "boliweiya nuo", aliases: ["bob"], flag: "🇧🇴", decimals: 2),
        FiatCurrency(code: "GTQ", zh: "危地马拉格查尔", en: "Guatemalan Quetzal", pinyin: "weidimala gechaer", aliases: ["格查尔", "gtq", "quetzal"], flag: "🇬🇹", decimals: 2),
        FiatCurrency(code: "CRC", zh: "哥斯达黎加科朗", en: "Costa Rican Colon", pinyin: "gesidalijia kelang", aliases: ["crc"], flag: "🇨🇷", decimals: 0),
        FiatCurrency(code: "DOP", zh: "多米尼加比索", en: "Dominican Peso", pinyin: "duominijia bisuo", aliases: ["dop"], flag: "🇩🇴", decimals: 2),
        FiatCurrency(code: "JMD", zh: "牙买加元", en: "Jamaican Dollar", pinyin: "yamaijiayuan", aliases: ["jmd"], flag: "🇯🇲", decimals: 2),
        FiatCurrency(code: "TTD", zh: "特立尼达和多巴哥元", en: "Trinidad and Tobago Dollar", pinyin: "telinida heduobage yuan", aliases: ["ttd"], flag: "🇹🇹", decimals: 2),
        FiatCurrency(code: "FJD", zh: "斐济元", en: "Fijian Dollar", pinyin: "feijiyuan", aliases: ["fjd"], flag: "🇫🇯", decimals: 2),
    ]
// <<< END GENERATED CATALOG

    private static let byCodeIndex: [String: FiatCurrency] = Dictionary(
        all.map { ($0.code, $0) },
        uniquingKeysWith: { first, _ in first }
    )

    public static func byCode(_ code: String) -> FiatCurrency? {
        byCodeIndex[code.uppercased()]
    }

    /// 实时过滤：中文名、英文名、拼音、别名或 3 位代码都能命中。
    public static func search(_ query: String, limit: Int = 14) -> [FiatCurrency] {
        let q = normalize(query)
        guard !q.isEmpty else { return Array(all.prefix(limit)) }
        var hits: [(rank: Int, index: Int, currency: FiatCurrency)] = []
        for (index, currency) in all.enumerated() {
            if let rank = currency.matchRank(q) {
                hits.append((rank, index, currency))
            }
        }
        hits.sort { $0.rank == $1.rank ? $0.index < $1.index : $0.rank < $1.rank }
        return hits.prefix(limit).map(\.currency)
    }

    /// 去掉空白与分隔符再比较，让「hong kong」「Hong-Kong」都能匹配。
    static func normalize(_ text: String) -> String {
        let separators: Set<Character> = [" ", "\t", "\n", "-", "_", ".", "·", "/"]
        return String(text.lowercased().filter { !separators.contains($0) })
    }
}

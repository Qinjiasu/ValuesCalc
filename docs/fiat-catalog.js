/* 三观计算器 · 法币中英文对照表 + 即时搜索
 * 数据段由 ios-apps/ValuesCalc/scripts/gen_fiat_catalog.py 从 fiat_catalog.json 生成，
 * 需要增删货币请改那边的 JSON 再重新生成，不要手改 BEGIN/END 之间的内容。 */
(function () {
  // >>> BEGIN GENERATED CATALOG
  var FIAT_CATALOG = [
    { code: "USD", zh: "美元", en: "US Dollar", py: "meiyuan", alias: ["美金", "美刀", "dollar", "usd", "刀"], flag: "🇺🇸", dp: 2 },
    { code: "CNY", zh: "人民币", en: "Chinese Yuan", py: "renminbi", alias: ["元", "块", "rmb", "cny", "人民币元", "人仔"], flag: "🇨🇳", dp: 2 },
    { code: "HKD", zh: "港币", en: "Hong Kong Dollar", py: "gangbi", alias: ["港元", "港纸", "hkd"], flag: "🇭🇰", dp: 2 },
    { code: "MOP", zh: "澳门元", en: "Macanese Pataca", py: "aomenyuan", alias: ["澳门币", "葡币", "mop", "pataca"], flag: "🇲🇴", dp: 2 },
    { code: "TWD", zh: "新台币", en: "New Taiwan Dollar", py: "xintaibi", alias: ["台币", "twd"], flag: "🇹🇼", dp: 2 },
    { code: "JPY", zh: "日元", en: "Japanese Yen", py: "riyuan", alias: ["日币", "yen", "jpy"], flag: "🇯🇵", dp: 0 },
    { code: "KRW", zh: "韩元", en: "Korean Won", py: "hanyuan", alias: ["韩币", "won", "krw"], flag: "🇰🇷", dp: 0 },
    { code: "EUR", zh: "欧元", en: "Euro", py: "ouyuan", alias: ["欧罗", "euro", "eur"], flag: "🇪🇺", dp: 2 },
    { code: "GBP", zh: "英镑", en: "British Pound", py: "yingbang", alias: ["英磅", "pound", "gbp", "sterling"], flag: "🇬🇧", dp: 2 },
    { code: "AUD", zh: "澳元", en: "Australian Dollar", py: "aoyuan", alias: ["澳大利亚元", "澳币", "澳纸", "aud"], flag: "🇦🇺", dp: 2 },
    { code: "NZD", zh: "新西兰元", en: "New Zealand Dollar", py: "xinxilan yuan", alias: ["纽元", "纽币", "nzd"], flag: "🇳🇿", dp: 2 },
    { code: "CAD", zh: "加元", en: "Canadian Dollar", py: "jiayuan", alias: ["加拿大元", "加币", "cad"], flag: "🇨🇦", dp: 2 },
    { code: "SGD", zh: "新加坡元", en: "Singapore Dollar", py: "xinjiapo yuan", alias: ["新元", "新币", "sgd"], flag: "🇸🇬", dp: 2 },
    { code: "CHF", zh: "瑞郎", en: "Swiss Franc", py: "ruilang", alias: ["瑞士法郎", "chf", "franc"], flag: "🇨🇭", dp: 2 },
    { code: "THB", zh: "泰铢", en: "Thai Baht", py: "taizhu", alias: ["泰币", "baht", "thb"], flag: "🇹🇭", dp: 2 },
    { code: "VND", zh: "越南盾", en: "Vietnamese Dong", py: "yuenandun", alias: ["越盾", "vnd", "dong"], flag: "🇻🇳", dp: 0 },
    { code: "MYR", zh: "马来西亚林吉特", en: "Malaysian Ringgit", py: "malaixiya linjite", alias: ["马币", "林吉特", "myr", "ringgit"], flag: "🇲🇾", dp: 2 },
    { code: "IDR", zh: "印尼盾", en: "Indonesian Rupiah", py: "yinnidun", alias: ["印尼卢比", "idr", "rupiah"], flag: "🇮🇩", dp: 0 },
    { code: "PHP", zh: "菲律宾比索", en: "Philippine Peso", py: "feilvbin bisuo", alias: ["菲币", "比索", "php", "peso"], flag: "🇵🇭", dp: 2 },
    { code: "INR", zh: "印度卢比", en: "Indian Rupee", py: "yindu lubi", alias: ["卢比", "inr", "rupee"], flag: "🇮🇳", dp: 2 },
    { code: "PKR", zh: "巴基斯坦卢比", en: "Pakistani Rupee", py: "bajisitan lubi", alias: ["pkr"], flag: "🇵🇰", dp: 2 },
    { code: "BDT", zh: "孟加拉塔卡", en: "Bangladeshi Taka", py: "mengjiala taka", alias: ["塔卡", "bdt", "taka"], flag: "🇧🇩", dp: 2 },
    { code: "LKR", zh: "斯里兰卡卢比", en: "Sri Lankan Rupee", py: "sililanka lubi", alias: ["lkr"], flag: "🇱🇰", dp: 2 },
    { code: "NPR", zh: "尼泊尔卢比", en: "Nepalese Rupee", py: "niboer lubi", alias: ["npr"], flag: "🇳🇵", dp: 2 },
    { code: "MMK", zh: "缅元", en: "Myanmar Kyat", py: "mianyuan", alias: ["缅甸元", "mmk", "kyat"], flag: "🇲🇲", dp: 0 },
    { code: "KHR", zh: "柬埔寨瑞尔", en: "Cambodian Riel", py: "jianpuzhai ruier", alias: ["瑞尔", "khr", "riel"], flag: "🇰🇭", dp: 0 },
    { code: "LAK", zh: "老挝基普", en: "Lao Kip", py: "laowo jipu", alias: ["基普", "lak", "kip"], flag: "🇱🇦", dp: 0 },
    { code: "BND", zh: "文莱元", en: "Brunei Dollar", py: "wenlaiyuan", alias: ["汶莱元", "bnd"], flag: "🇧🇳", dp: 2 },
    { code: "TRY", zh: "土耳其里拉", en: "Turkish Lira", py: "tuerqi lila", alias: ["里拉", "tl", "try", "lira"], flag: "🇹🇷", dp: 2 },
    { code: "AED", zh: "阿联酋迪拉姆", en: "UAE Dirham", py: "alianqiu dilamu", alias: ["迪拉姆", "阿联酋", "aed", "dirham", "迪拜"], flag: "🇦🇪", dp: 2 },
    { code: "SAR", zh: "沙特里亚尔", en: "Saudi Riyal", py: "shate liyaer", alias: ["里亚尔", "沙币", "sar", "riyal"], flag: "🇸🇦", dp: 2 },
    { code: "QAR", zh: "卡塔尔里亚尔", en: "Qatari Riyal", py: "kataer liyaer", alias: ["qar"], flag: "🇶🇦", dp: 2 },
    { code: "KWD", zh: "科威特第纳尔", en: "Kuwaiti Dinar", py: "keweite dinaer", alias: ["第纳尔", "kwd", "dinar"], flag: "🇰🇼", dp: 3 },
    { code: "BHD", zh: "巴林第纳尔", en: "Bahraini Dinar", py: "balin dinaer", alias: ["bhd"], flag: "🇧🇭", dp: 3 },
    { code: "OMR", zh: "阿曼里亚尔", en: "Omani Rial", py: "aman liyaer", alias: ["omr", "rial"], flag: "🇴🇲", dp: 3 },
    { code: "JOD", zh: "约旦第纳尔", en: "Jordanian Dinar", py: "yuedan dinaer", alias: ["jod"], flag: "🇯🇴", dp: 3 },
    { code: "ILS", zh: "以色列谢克尔", en: "Israeli Shekel", py: "yiselie xiekeer", alias: ["谢克尔", "ils", "shekel"], flag: "🇮🇱", dp: 2 },
    { code: "LBP", zh: "黎巴嫩镑", en: "Lebanese Pound", py: "libanen bang", alias: ["lbp"], flag: "🇱🇧", dp: 0 },
    { code: "IQD", zh: "伊拉克第纳尔", en: "Iraqi Dinar", py: "yilake dinaer", alias: ["iqd"], flag: "🇮🇶", dp: 0 },
    { code: "IRR", zh: "伊朗里亚尔", en: "Iranian Rial", py: "yilang liyaer", alias: ["irr"], flag: "🇮🇷", dp: 0 },
    { code: "AFN", zh: "阿富汗尼", en: "Afghan Afghani", py: "afuhan ni", alias: ["afn", "afghani"], flag: "🇦🇫", dp: 2 },
    { code: "EGP", zh: "埃及镑", en: "Egyptian Pound", py: "aiji bang", alias: ["埃镑", "egp"], flag: "🇪🇬", dp: 2 },
    { code: "ZAR", zh: "南非兰特", en: "South African Rand", py: "nanfei lante", alias: ["兰特", "zar", "rand"], flag: "🇿🇦", dp: 2 },
    { code: "NGN", zh: "尼日利亚奈拉", en: "Nigerian Naira", py: "niriliya naila", alias: ["奈拉", "ngn", "naira"], flag: "🇳🇬", dp: 2 },
    { code: "KES", zh: "肯尼亚先令", en: "Kenyan Shilling", py: "kenniya xianling", alias: ["kes", "shilling"], flag: "🇰🇪", dp: 2 },
    { code: "GHS", zh: "加纳塞地", en: "Ghanaian Cedi", py: "jiana saidi", alias: ["塞地", "ghs", "cedi"], flag: "🇬🇭", dp: 2 },
    { code: "TZS", zh: "坦桑尼亚先令", en: "Tanzanian Shilling", py: "tansangniya xianling", alias: ["tzs"], flag: "🇹🇿", dp: 0 },
    { code: "UGX", zh: "乌干达先令", en: "Ugandan Shilling", py: "wuganda xianling", alias: ["ugx"], flag: "🇺🇬", dp: 0 },
    { code: "ETB", zh: "埃塞俄比亚比尔", en: "Ethiopian Birr", py: "aisaiebiya bier", alias: ["比尔", "etb", "birr"], flag: "🇪🇹", dp: 2 },
    { code: "MAD", zh: "摩洛哥迪拉姆", en: "Moroccan Dirham", py: "moluoge dilamu", alias: ["mad"], flag: "🇲🇦", dp: 2 },
    { code: "TND", zh: "突尼斯第纳尔", en: "Tunisian Dinar", py: "tunisi dinaer", alias: ["tnd"], flag: "🇹🇳", dp: 3 },
    { code: "DZD", zh: "阿尔及利亚第纳尔", en: "Algerian Dinar", py: "aerjiliya dinaer", alias: ["dzd"], flag: "🇩🇿", dp: 2 },
    { code: "MUR", zh: "毛里求斯卢比", en: "Mauritian Rupee", py: "maoliqiusi lubi", alias: ["mur"], flag: "🇲🇺", dp: 2 },
    { code: "RUB", zh: "卢布", en: "Russian Ruble", py: "lubu", alias: ["俄罗斯卢布", "俄币", "rub", "ruble"], flag: "🇷🇺", dp: 2 },
    { code: "UAH", zh: "乌克兰格里夫纳", en: "Ukrainian Hryvnia", py: "wukelan gelifuna", alias: ["格里夫纳", "uah", "hryvnia"], flag: "🇺🇦", dp: 2 },
    { code: "PLN", zh: "波兰兹罗提", en: "Polish Zloty", py: "bolan ziluoti", alias: ["兹罗提", "pln", "zloty"], flag: "🇵🇱", dp: 2 },
    { code: "CZK", zh: "捷克克朗", en: "Czech Koruna", py: "jieke kelang", alias: ["克朗", "czk", "koruna"], flag: "🇨🇿", dp: 2 },
    { code: "HUF", zh: "匈牙利福林", en: "Hungarian Forint", py: "xiongyali fulin", alias: ["福林", "huf", "forint"], flag: "🇭🇺", dp: 0 },
    { code: "RON", zh: "罗马尼亚列伊", en: "Romanian Leu", py: "luomaniya lieyi", alias: ["列伊", "ron", "leu"], flag: "🇷🇴", dp: 2 },
    { code: "BGN", zh: "保加利亚列弗", en: "Bulgarian Lev", py: "baojialiya liefu", alias: ["列弗", "bgn", "lev"], flag: "🇧🇬", dp: 2 },
    { code: "RSD", zh: "塞尔维亚第纳尔", en: "Serbian Dinar", py: "saierweiya dinaer", alias: ["rsd"], flag: "🇷🇸", dp: 2 },
    { code: "SEK", zh: "瑞典克朗", en: "Swedish Krona", py: "ruidian kelang", alias: ["sek", "krona"], flag: "🇸🇪", dp: 2 },
    { code: "NOK", zh: "挪威克朗", en: "Norwegian Krone", py: "nuowei kelang", alias: ["nok", "krone"], flag: "🇳🇴", dp: 2 },
    { code: "DKK", zh: "丹麦克朗", en: "Danish Krone", py: "danmai kelang", alias: ["dkk"], flag: "🇩🇰", dp: 2 },
    { code: "ISK", zh: "冰岛克朗", en: "Icelandic Krona", py: "bingdao kelang", alias: ["isk"], flag: "🇮🇸", dp: 0 },
    { code: "GEL", zh: "格鲁吉亚拉里", en: "Georgian Lari", py: "gelujiya lali", alias: ["拉里", "gel", "lari"], flag: "🇬🇪", dp: 2 },
    { code: "AMD", zh: "亚美尼亚德拉姆", en: "Armenian Dram", py: "yameiniya delamu", alias: ["德拉姆", "amd", "dram"], flag: "🇦🇲", dp: 2 },
    { code: "AZN", zh: "阿塞拜疆马纳特", en: "Azerbaijani Manat", py: "asaibaijiang manate", alias: ["马纳特", "azn", "manat"], flag: "🇦🇿", dp: 2 },
    { code: "KZT", zh: "哈萨克斯坦坚戈", en: "Kazakhstani Tenge", py: "hasakesitan jiange", alias: ["坚戈", "kzt", "tenge"], flag: "🇰🇿", dp: 2 },
    { code: "UZS", zh: "乌兹别克斯坦苏姆", en: "Uzbekistani Som", py: "wuzibiekesitan sumu", alias: ["苏姆", "uzs", "som"], flag: "🇺🇿", dp: 0 },
    { code: "MNT", zh: "蒙古图格里克", en: "Mongolian Tugrik", py: "menggu tugelike", alias: ["图格里克", "mnt", "tugrik"], flag: "🇲🇳", dp: 0 },
    { code: "BRL", zh: "巴西雷亚尔", en: "Brazilian Real", py: "baxi leiyaer", alias: ["雷亚尔", "brl", "real"], flag: "🇧🇷", dp: 2 },
    { code: "MXN", zh: "墨西哥比索", en: "Mexican Peso", py: "moxige bisuo", alias: ["mxn"], flag: "🇲🇽", dp: 2 },
    { code: "ARS", zh: "阿根廷比索", en: "Argentine Peso", py: "agenting bisuo", alias: ["ars"], flag: "🇦🇷", dp: 2 },
    { code: "CLP", zh: "智利比索", en: "Chilean Peso", py: "zhili bisuo", alias: ["clp"], flag: "🇨🇱", dp: 0 },
    { code: "COP", zh: "哥伦比亚比索", en: "Colombian Peso", py: "gelunbiya bisuo", alias: ["cop"], flag: "🇨🇴", dp: 0 },
    { code: "PEN", zh: "秘鲁索尔", en: "Peruvian Sol", py: "milu suer", alias: ["索尔", "pen", "sol"], flag: "🇵🇪", dp: 2 },
    { code: "UYU", zh: "乌拉圭比索", en: "Uruguayan Peso", py: "wulagui bisuo", alias: ["uyu"], flag: "🇺🇾", dp: 2 },
    { code: "BOB", zh: "玻利维亚诺", en: "Bolivian Boliviano", py: "boliweiya nuo", alias: ["bob"], flag: "🇧🇴", dp: 2 },
    { code: "GTQ", zh: "危地马拉格查尔", en: "Guatemalan Quetzal", py: "weidimala gechaer", alias: ["格查尔", "gtq", "quetzal"], flag: "🇬🇹", dp: 2 },
    { code: "CRC", zh: "哥斯达黎加科朗", en: "Costa Rican Colon", py: "gesidalijia kelang", alias: ["crc"], flag: "🇨🇷", dp: 0 },
    { code: "DOP", zh: "多米尼加比索", en: "Dominican Peso", py: "duominijia bisuo", alias: ["dop"], flag: "🇩🇴", dp: 2 },
    { code: "JMD", zh: "牙买加元", en: "Jamaican Dollar", py: "yamaijiayuan", alias: ["jmd"], flag: "🇯🇲", dp: 2 },
    { code: "TTD", zh: "特立尼达和多巴哥元", en: "Trinidad and Tobago Dollar", py: "telinida heduobage yuan", alias: ["ttd"], flag: "🇹🇹", dp: 2 },
    { code: "FJD", zh: "斐济元", en: "Fijian Dollar", py: "feijiyuan", alias: ["fjd"], flag: "🇫🇯", dp: 2 },
  ];
// <<< END GENERATED CATALOG

  var CODE_INDEX = {};
  for (var i = 0; i < FIAT_CATALOG.length; i++) {
    CODE_INDEX[FIAT_CATALOG[i].code] = FIAT_CATALOG[i];
  }

  function normalize(text) {
    return String(text == null ? "" : text)
      .toLowerCase()
      .replace(/[\s\-_.·]/g, "");
  }

  function matchRank(f, q) {
    var code = f.code.toLowerCase();
    if (code === q) return 0;
    if (code.indexOf(q) === 0) return 1;
    var zh = normalize(f.zh);
    var en = normalize(f.en);
    var py = normalize(f.py);
    var aliases = (f.alias || []).map(normalize);
    if (zh === q) return 2;
    for (var i = 0; i < aliases.length; i++) {
      if (aliases[i] === q) return 2;
    }
    if (zh.indexOf(q) === 0) return 3;
    if (py.indexOf(q) === 0) return 3;
    for (var j = 0; j < aliases.length; j++) {
      if (aliases[j].indexOf(q) === 0) return 3;
    }
    if (zh.indexOf(q) > 0) return 4;
    if (en.indexOf(q) === 0) return 4;
    if (py.indexOf(q) > 0) return 5;
    if (en.indexOf(q) > 0) return 5;
    for (var k = 0; k < aliases.length; k++) {
      if (aliases[k].indexOf(q) > 0) return 5;
    }
    return -1;
  }

  function search(query, limit) {
    var max = limit || 14;
    var q = normalize(query);
    if (!q) return FIAT_CATALOG.slice(0, max);
    var hits = [];
    for (var i = 0; i < FIAT_CATALOG.length; i++) {
      var rank = matchRank(FIAT_CATALOG[i], q);
      if (rank >= 0) hits.push({ rank: rank, index: i, f: FIAT_CATALOG[i] });
    }
    hits.sort(function (a, b) {
      return a.rank - b.rank || a.index - b.index;
    });
    return hits.slice(0, max).map(function (h) {
      return h.f;
    });
  }

  function byCode(code) {
    return CODE_INDEX[String(code || "").toUpperCase()] || null;
  }

  window.FiatCatalog = {
    list: FIAT_CATALOG,
    search: search,
    byCode: byCode,
  };
})();

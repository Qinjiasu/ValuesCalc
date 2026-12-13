# 三观计算器（ValuesCalc）App Store 上架全套指引

## 一、商店元数据准备（可直接复制提交）

- **App 名称**：三观计算器 - 币价与汇率实时换算
- **英文名称**：ValuesCalc: Crypto & Fiat
- **副标题**：加密代币与全球法币多栏联动速算
- **主要类别**：工具（Utilities）
- **次要类别**：财务（Finance）
- **主语言**：简体中文（建议附带英语本地化）
- **App 适用分级**：4+（无任何年龄限制内容）
- **关键词（100字符内）**：
  `汇率换算,币价计算器,比特币,OKB,以太坊,加密货币,法币汇率,多币种联动,价值观纠正器,数字货币换算`

### 宣传文本与描述（Description）
```text
三观计算器是一款专为 Web3 投资者、全球旅居者与多币种持有者设计的极简多币种联动计算器。

告别在不同交易所和汇率软件之间来回切换的繁琐！在同一个面板中，只需输入任意一个币种的金额或算式，其余所有代币与法币瞬间全量联动换算。

【核心特色】
1. 多栏同时联动：支持 BTC、OKB、ETH、SOL、BNB、USDT、USD、CNY、HKD 等 19+ 种主流加密资产与全球法币实时换算。
2. 内置全功能算式键盘：支持加减乘除连环混合运算，即敲即算。
3. 三大单位分组：加密货币（10 个主流币种）、法币（含全球 160+ 货币代码）、实物锚点（猪脚饭、KFC、瑞幸咖啡、iPhone、MacBook、新能源轿跑、腕表、大平层首付），把一笔钱换算成你熟悉的日常价位。
4. 自定义单位：搜索任意代币按 CoinGecko 实时价添加；输入货币代码添加法币；录入名称、Emoji 与单价创建专属实物单位，保存在本机。
5. 毫秒级汇率自动同步：聚合主流行情源与外汇公开中间价，离线自动回退基准保证流畅。
6. 一键生成对比分享海报：轻松导出精美对比图，直达社交平台。
7. 纯净隐私：无开屏广告、无追踪 SDK、无需登录注册，所有偏好设置均保存在本地。
```

---

## 二、内购配置（App Store Connect）

- **商品类型**：非消耗型项目（Non-Consumable）
- **Reference Name**：ValuesCalc Pro Lifetime
- **Product ID**：`com.qgg.valuescalc.pro.lifetime`
- **价格等级**：Tier 1（$0.99 美元 / ¥6.00 人民币 / HK$8.00 港币）
- **开启家人共享（Family Sharing）**：勾选“开启”
- **本地化描述**：
  - 中文：三观计算器 Pro 终身版 —— 一次买断，解锁全部 19+ 种加密代币与全球法币任意自由组合排布、自定义代币・法币・实物单位与无水印导出。
  - 英文：ValuesCalc Pro Lifetime —— One-time unlock for all 19+ cryptos & fiats, custom tokens, fiats and real-life price anchors, plus watermark-free export.

---

## 三、合规网址（已备齐，直接部署 GitHub Pages）

- **隐私政策网址（Privacy Policy URL）**：
  `https://qinjiasu.github.io/ValuesCalc/privacy-policy.html`
- **技术支持网址（Support URL）**：
  `https://qinjiasu.github.io/ValuesCalc/support.html`

> 只要在你的 GitHub 仓库（建议名 `ValuesCalc`）开启 Settings → Pages（Source 选择 `main` 分支的 `/docs` 目录），上面两个链接就会自动全球生效，0 成本免买服务器！

---

## 四、免 Mac 云端自动编译（通过你的 GitHub）

因为你目前手头是 Windows 电脑，无需购买 Mac：
1. 本工程已内置 `.github/workflows/build.yml`。
2. 将本工程上传至你的 GitHub（`@Qinjiasu`）私有或公开仓库。
3. GitHub Actions 每次提交代码都会自动调用苹果官方的 `macos-14` 环境进行免费云端编译和语法校验。
4. 后续配置好开发者证书后，即可通过 Fastlane 或 Actions 自动将构建好的 `.ipa` 推送给 App Store Connect 进行 TestFlight 测试与提交审核。

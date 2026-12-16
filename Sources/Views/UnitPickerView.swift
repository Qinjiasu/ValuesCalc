import SwiftUI

public struct UnitPickerView: View {
    @EnvironmentObject private var currencyService: CurrencyService
    @EnvironmentObject private var unitStore: UnitStore
    @EnvironmentObject private var storeManager: StoreManager
    @Environment(\.dismiss) private var dismiss

    public let rowIndex: Int
    private let onSelect: (UnitItem) -> Void
    private let onRequestPro: () -> Void

    private enum Mode: String {
        case list, token, fiat, item

        var title: String {
            switch self {
            case .list: return "选择单位"
            case .token: return "自定义代币"
            case .fiat: return "自定义法币"
            case .item: return "自定义实物"
            }
        }
    }

    @State private var mode: Mode = .list
    @State private var toast: String?

    @State private var tokenQuery: String = ""
    @State private var tokenResults: [TokenQuote] = []
    @State private var isSearching: Bool = false
    @State private var searchError: String?

    @State private var fiatQuery: String = ""

    @State private var itemName: String = ""
    @State private var itemEmoji: String = "🎁"
    @State private var itemPrice: String = ""
    @State private var itemPriceInCNY: Bool = true

    public init(rowIndex: Int, onSelect: @escaping (UnitItem) -> Void, onRequestPro: @escaping () -> Void) {
        self.rowIndex = rowIndex
        self.onSelect = onSelect
        self.onRequestPro = onRequestPro
    }

    public var body: some View {
        NavigationStack {
            content
                .navigationTitle(mode.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        if mode != .list {
                            Button("返回列表") {
                                mode = .list
                            }
                            .font(.system(size: 14, weight: .medium))
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("完成") {
                            dismiss()
                        }
                        .font(.system(size: 15, weight: .semibold))
                    }
                }
                .overlay(alignment: .bottom) {
                    if let toast {
                        Text(toast)
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.black.opacity(0.85))
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                            .padding(.bottom, 24)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: toast)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch mode {
        case .list:
            unitList
        case .token:
            tokenPanel
        case .fiat:
            fiatPanel
        case .item:
            itemPanel
        }
    }

    // MARK: - Unit list

    private var unitList: some View {
        List {
            Section {
                ForEach(unitStore.units(in: .crypto)) { unit in
                    unitRow(unit)
                }
                actionRow(icon: "magnifyingglass", title: "自定义代币", desc: "搜索添加任意币种实时价", action: { mode = .token })
            } header: {
                sectionHeader("加密货币", note: "10 个主流币种 + 任意代币")
            }

            Section {
                ForEach(unitStore.units(in: .fiat)) { unit in
                    unitRow(unit)
                }
                actionRow(icon: "banknote", title: "自定义法币", desc: "中文名 / 英文 / 代码搜 85 种法币", action: { mode = .fiat })
            } header: {
                sectionHeader("法币", note: "全球 160+ 货币代码")
            }

            Section {
                ForEach(unitStore.units(in: .item)) { unit in
                    unitRow(unit)
                }
                actionRow(icon: "plus.circle", title: "自定义实物", desc: "名称 + Emoji + 人民币/美元单价", action: { mode = .item })
            } header: {
                sectionHeader("实物（三观锚点）", note: "用一个熟悉的价格丈量世界")
            }
        }
        .listStyle(.insetGrouped)
    }

    private func sectionHeader(_ title: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.secondary)
            Text(note)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.secondary.opacity(0.8))
        }
        .textCase(nil)
    }

    private func unitRow(_ unit: UnitItem) -> some View {
        let locked = isLocked(unit)
        let selected = unitStore.rowCodes.indices.contains(rowIndex) && unitStore.rowCodes[rowIndex] == unit.code
        return Button {
            select(unit)
        } label: {
            HStack(spacing: 12) {
                UnitBadge(unit: unit, size: 28)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(unit.category == .item ? unit.displayLabel : unit.code)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.primary)

                        if locked {
                            Text("PRO")
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .clipShape(Capsule())
                        }
                    }

                    Text(unit.detailText)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.orange)
                } else if unit.category == .item, let price = unit.usdPrice {
                    Text(UnitItem.priceText(price))
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func actionRow(icon: String, title: String, desc: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.orange)
                    .frame(width: 28, height: 28)
                    .background(Color.orange.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)

                        if !storeManager.isPro {
                            Text("PRO")
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .clipShape(Capsule())
                        }
                    }
                    Text(desc)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Custom token

    private var tokenPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("搜索代币（如 PEPE、ARB、ONDO、BEM）")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    TextField("代币符号或名称", text: $tokenQuery)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .padding(.horizontal, 12)
                        .frame(height: 44)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(11)
                        .overlay(
                            RoundedRectangle(cornerRadius: 11)
                                .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                        )
                        .onSubmit(runSearch)

                    Button(action: runSearch) {
                        Text("搜索")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 18)
                            .frame(height: 44)
                            .background(Color.orange)
                            .cornerRadius(11)
                    }
                    .disabled(isSearching)
                }

                if isSearching {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("正在查询实时币价…")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                } else if let searchError {
                    Text(searchError)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }

                ForEach(tokenResults) { quote in
                    Button {
                        addToken(quote)
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Text(String(quote.symbol.prefix(1)))
                                        .font(.system(size: 13, weight: .black))
                                        .foregroundColor(.white)
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(quote.symbol)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.primary)
                                Text(quote.name)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }

                            Spacer(minLength: 8)

                            Text(UnitItem.priceText(quote.usdPrice))
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 54)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                Text("实时价来自 CoinGecko（OKX 现货兜底），添加后会记住该代币；点「刷新」可更新报价。")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(16)
        }
    }

    private func runSearch() {
        let query = tokenQuery
        isSearching = true
        searchError = nil
        Task { @MainActor in
            do {
                tokenResults = try await currencyService.searchTokens(query)
            } catch {
                tokenResults = []
                searchError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            }
            isSearching = false
        }
    }

    private func addToken(_ quote: TokenQuote) {
        let unit = currencyService.unit(from: quote)
        unitStore.upsert(unit)
        currencyService.applyFixedPrices([unit])
        commit(unit)
    }

    // MARK: - Custom fiat

    private var fiatPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("搜中文名 / 英文名 / 3 位代码（里拉、里亚尔、dirham、TRY、AED）")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)

                TextField("例如 土耳其里拉 / TRY", text: $fiatQuery)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(11)
                    .overlay(
                        RoundedRectangle(cornerRadius: 11)
                            .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                    )
                    .onSubmit { addFiat(nil) }

                if fiatResults.isEmpty {
                    Text("没有匹配的法币，换中文名试试，或直接在下面按代码添加。")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .padding(.vertical, 4)
                }

                ForEach(fiatResults) { currency in
                    fiatRow(currency)
                }

                if let raw = rawFiatCode {
                    Button {
                        addFiat(nil)
                    } label: {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color.orange.opacity(0.15))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Text("💱")
                                        .font(.system(size: 13))
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text("按代码添加 \(raw)")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.primary)
                                Text("列表未收录时也能取实时汇率")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }

                            Spacer(minLength: 8)

                            Text(fiatRateTag(raw))
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 54)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                Text("收录 85 种常用法币（中文名、英文名、拼音、别名都能搜）；列表里没有的，直接输入 3 位代码也能取实时汇率。")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(16)
        }
    }

    private var fiatResults: [FiatCurrency] {
        FiatCatalog.search(fiatQuery, limit: 14)
    }

    /// 输入了 3 个字母、且目录里没有同名项时，给一个「按代码添加」的行。
    private var rawFiatCode: String? {
        let raw = fiatQuery.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard raw.count == 3, raw.allSatisfy({ $0.isLetter }) else { return nil }
        if fiatResults.contains(where: { $0.code == raw }) { return nil }
        return raw
    }

    private func fiatRateTag(_ code: String) -> String {
        guard let rate = currencyService.ratesPerUSD[code], rate > 0 else { return "—" }
        return "1 \(code) ≈ " + UnitItem.priceText(1 / rate)
    }

    private func fiatRow(_ currency: FiatCurrency) -> some View {
        let selected = unitStore.rowCodes.indices.contains(rowIndex) && unitStore.rowCodes[rowIndex] == currency.code
        return Button {
            addFiat(currency)
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 28, height: 28)
                    .overlay(
                        Text(currency.flag.isEmpty ? "💱" : currency.flag)
                            .font(.system(size: 13))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(currency.zh)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Text("\(currency.code) · \(currency.en)")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.orange)
                } else {
                    Text(fiatRateTag(currency.code))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 54)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func addFiat(_ currency: FiatCurrency?) {
        let code = currency?.code ?? fiatQuery.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard code.count == 3, code.allSatisfy({ $0.isLetter }) else {
            showToast("请输入 3 位国际货币代码")
            return
        }
        guard currencyService.hasRate(code) else {
            showToast("暂无 \(code) 汇率，请先点刷新再试")
            return
        }
        let unit = currency?.unitItem ?? UnitItem(
            code: code,
            name: code + " 法币",
            category: .fiat,
            tag: "💱",
            isEmoji: true,
            colorHex: "#0EA5E9",
            decimalPlaces: 2,
            isCustom: true
        )
        unitStore.upsert(unit)
        commit(unit)
    }

    // MARK: - Custom item

    private var itemPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                fieldLabel("实物名称（如：奶茶、显卡、机票）")
                TextField("例如：霸王茶姬", text: $itemName)
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(11)
                    .overlay(
                        RoundedRectangle(cornerRadius: 11)
                            .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                    )

                HStack(alignment: .bottom, spacing: 10) {
                    VStack(alignment: .leading, spacing: 6) {
                        fieldLabel("图标")
                        TextField("🎁", text: $itemEmoji)
                            .multilineTextAlignment(.center)
                            .frame(width: 62, height: 44)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(11)
                            .overlay(
                                RoundedRectangle(cornerRadius: 11)
                                    .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                            )
                            .onChange(of: itemEmoji) { _, newValue in
                                if newValue.count > 2 {
                                    itemEmoji = String(newValue.prefix(2))
                                }
                            }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        fieldLabel("单价")
                        TextField("例如：20", text: $itemPrice)
                            .keyboardType(.decimalPad)
                            .padding(.horizontal, 12)
                            .frame(height: 44)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .cornerRadius(11)
                            .overlay(
                                RoundedRectangle(cornerRadius: 11)
                                    .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                            )
                    }
                }

                Picker("计价货币", selection: $itemPriceInCNY) {
                    Text("人民币 CNY").tag(true)
                    Text("美元 USD").tag(false)
                }
                .pickerStyle(.segmented)

                Button(action: saveItem) {
                    Text("保存并使用")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.orange)
                        .cornerRadius(12)
                }
                .padding(.top, 4)

                Text("单价会折算成美元固定保存，之后按实时汇率换算成任何单位。")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(16)
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.secondary)
    }

    private func saveItem() {
        let name = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
        let emoji = itemEmoji.trimmingCharacters(in: .whitespacesAndNewlines)
        let priceText = itemPrice.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, let price = Double(priceText), price > 0 else {
            showToast("请填写名称和有效价格")
            return
        }

        let usdPrice: Double
        if itemPriceInCNY {
            let cnyPerUSD = currencyService.ratesPerUSD["CNY"] ?? 6.70
            guard cnyPerUSD > 0 else {
                showToast("缺少人民币汇率，请先刷新")
                return
            }
            usdPrice = price / cnyPerUSD
        } else {
            usdPrice = price
        }

        let unit = UnitItem(
            code: "CUSTOM_" + String(Int(Date().timeIntervalSince1970 * 1000)),
            name: name,
            label: name,
            category: .item,
            tag: emoji.isEmpty ? "🎁" : emoji,
            isEmoji: true,
            colorHex: "#F59E0B",
            decimalPlaces: 1,
            usdPrice: usdPrice,
            isCustom: true
        )
        unitStore.upsert(unit)
        currencyService.applyFixedPrices([unit])
        commit(unit)
    }

    // MARK: - Selection

    private func isLocked(_ unit: UnitItem) -> Bool {
        if storeManager.isPro { return false }
        return !unitStore.isFree(unit)
    }

    private func select(_ unit: UnitItem) {
        guard !isLocked(unit) else {
            dismiss()
            onRequestPro()
            return
        }
        commit(unit)
    }

    private func commit(_ unit: UnitItem) {
        if unit.category != .item, unit.usdPrice == nil, !currencyService.hasRate(unit.code) {
            showToast("暂无 \(unit.code) 汇率，请先刷新")
            return
        }
        currencyService.applyFixedPrices([unit])
        unitStore.setRow(code: unit.code, at: rowIndex)
        onSelect(unit)
        dismiss()
    }

    private func showToast(_ message: String) {
        toast = message
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if toast == message {
                toast = nil
            }
        }
    }
}

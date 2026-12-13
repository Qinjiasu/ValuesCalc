import SwiftUI
import UIKit

public struct ContentView: View {
    @EnvironmentObject private var currencyService: CurrencyService
    @EnvironmentObject private var unitStore: UnitStore
    @EnvironmentObject private var storeManager: StoreManager

    @AppStorage("vc_appearance") private var appearance: String = "light"
    @AppStorage("vc_last_expr") private var activeExpression: String = ""
    @AppStorage("vc_preset") private var presetIndex: Int = 0

    @State private var activeIndex: Int = 0

    @State private var showPicker: Bool = false
    @State private var pickerRowIndex: Int = 0

    @State private var showPaywall: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var shareImage: UIImage? = nil
    @State private var toastMessage: String? = nil

    public init() {}

    private var presets: [(name: String, codes: [String])] {
        [
            ("常用", UnitCatalog.defaultRowCodes),
            ("出行", UnitCatalog.travelRowCodes),
            ("三观", UnitCatalog.funRowCodes)
        ]
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                topHeader

                VStack(spacing: 6) {
                    ForEach(0..<UnitCatalog.rowCodeCount, id: \.self) { idx in
                        let unit = unitStore.unit(for: rowCode(at: idx))
                        UnitRowView(
                            unit: unit,
                            displayValue: displayValue(for: idx),
                            isActive: idx == activeIndex,
                            isLocked: isLocked(unit),
                            onSelectRow: {
                                if activeIndex != idx {
                                    let currentVal = numericValue(for: idx)
                                    activeIndex = idx
                                    activeExpression = currentVal != nil ? String(currentVal!) : ""
                                }
                            },
                            onChangeUnit: {
                                pickerRowIndex = idx
                                showPicker = true
                            }
                        )
                    }
                }
                .padding(.horizontal, 14)

                Spacer(minLength: 4)

                KeypadView { key in
                    handleKeypad(key)
                }
                .padding(.horizontal, 14)

                HStack(spacing: 10) {
                    Button(action: cyclePreset) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text(presets[safePresetIndex].name + "预设")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                        )
                    }

                    Button(action: triggerShare) {
                        HStack(spacing: 4) {
                            Image(systemName: "square.and.arrow.up")
                            Text("保存分享图")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                        )
                    }

                    if !storeManager.isPro {
                        Button(action: { showPaywall = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text("Pro")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 12)
                            .frame(height: 38)
                            .background(Color.orange.opacity(0.15))
                            .foregroundColor(.orange)
                            .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .task {
                currencyService.applyFixedPrices(unitStore.allUnits)
                await currencyService.fetchRates()
                currencyService.applyFixedPrices(unitStore.allUnits)
            }
            .sheet(isPresented: $showPicker) {
                UnitPickerView(
                    rowIndex: pickerRowIndex,
                    onSelect: { unit in
                        showToast("已选择 \(unit.displayLabel)")
                    },
                    onRequestPro: {
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 420_000_000)
                            showPaywall = true
                        }
                    }
                )
            }
            .sheet(isPresented: $showPaywall) {
                ProPaywallView()
            }
            .sheet(isPresented: $showShareSheet) {
                if let image = shareImage {
                    ActivityView(activityItems: [image])
                }
            }
            .overlay(alignment: .bottom) {
                if let toast = toastMessage {
                    Text(toast)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.85))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                        .padding(.bottom, 60)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: toastMessage)
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }

    private var isDark: Bool {
        appearance == "dark"
    }

    private var safePresetIndex: Int {
        min(max(presetIndex, 0), presets.count - 1)
    }

    private var topHeader: some View {
        HStack(spacing: 10) {
            Image("avatar")
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(Color.orange, lineWidth: 1.5)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("三观计算器")
                        .font(.system(size: 18, weight: .black))
                        .foregroundColor(.primary)

                    if storeManager.isPro {
                        Text("PRO")
                            .font(.system(size: 9, weight: .black))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .clipShape(Capsule())
                    }
                }

                HStack(spacing: 5) {
                    Circle()
                        .fill(currencyService.isLoading ? Color.orange : (currencyService.isOffline ? Color.gray : Color.green))
                        .frame(width: 6, height: 6)

                    Text(currencyService.statusMessage)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            HStack(spacing: 8) {
                Button(action: toggleAppearance) {
                    Image(systemName: isDark ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(width: 34, height: 34)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(9)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                        )
                }

                if let url = URL(string: "https://x.com/Qgg1688") {
                    Link(destination: url) {
                        Text("𝕏")
                            .font(.system(size: 14, weight: .heavy))
                            .frame(width: 34, height: 34)
                            .background(Color(UIColor.secondarySystemGroupedBackground))
                            .foregroundColor(.primary)
                            .cornerRadius(9)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9)
                                    .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                            )
                    }
                }

                Button(action: refreshRates) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(width: 34, height: 34)
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(9)
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                        )
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 4)
    }

    // MARK: - Data

    private func rowCode(at index: Int) -> String {
        guard unitStore.rowCodes.indices.contains(index) else {
            return UnitCatalog.defaultRowCodes[min(index, UnitCatalog.defaultRowCodes.count - 1)]
        }
        return unitStore.rowCodes[index]
    }

    private func isLocked(_ unit: UnitItem) -> Bool {
        if storeManager.isPro { return false }
        return !unitStore.isFree(unit)
    }

    private func displayValue(for idx: Int) -> String {
        if idx == activeIndex {
            return activeExpression
        }
        guard let activeVal = ExpressionEvaluator.evaluate(activeExpression) else {
            return ""
        }
        let fromCode = rowCode(at: activeIndex)
        let toCode = rowCode(at: idx)
        guard let converted = currencyService.convert(amount: activeVal, from: fromCode, to: toCode) else {
            return ""
        }
        let unit = unitStore.unit(for: toCode)
        return ExpressionEvaluator.format(converted, decimalPlaces: unit.decimalPlaces)
    }

    private func numericValue(for idx: Int) -> Double? {
        if idx == activeIndex {
            return ExpressionEvaluator.evaluate(activeExpression)
        }
        let str = displayValue(for: idx)
        return ExpressionEvaluator.evaluate(str)
    }

    // MARK: - Actions

    private func handleKeypad(_ key: String) {
        if key == "C" {
            activeExpression = ""
        } else if key == "BACK" {
            if !activeExpression.isEmpty {
                activeExpression.removeLast()
            }
        } else if key == "=" {
            if let res = ExpressionEvaluator.evaluate(activeExpression) {
                activeExpression = String(format: "%g", res)
            }
        } else {
            if key == "." {
                let parts = activeExpression.components(separatedBy: CharacterSet(charactersIn: "+-*/"))
                if let last = parts.last, last.contains(".") {
                    return
                }
            }
            activeExpression.append(key)
        }
    }

    private func cyclePreset() {
        let next = (safePresetIndex + 1) % presets.count
        presetIndex = next
        unitStore.applyPreset(presets[next].codes)
        showToast("已切换：\(presets[next].name)预设")
    }

    private func toggleAppearance() {
        appearance = isDark ? "light" : "dark"
    }

    private func refreshRates() {
        Task { @MainActor in
            await currencyService.fetchRates()
            currencyService.applyFixedPrices(unitStore.allUnits)
            showToast(currencyService.isOffline ? "离线：使用内置汇率" : "汇率已更新")
        }
    }

    private func triggerShare() {
        let units = (0..<UnitCatalog.rowCodeCount).map { unitStore.unit(for: rowCode(at: $0)) }
        let values = (0..<UnitCatalog.rowCodeCount).map { displayValue(for: $0) }
        let card = ShareCardView(rowUnits: units, rowValues: values, activeIndex: activeIndex)
        if let img = card.renderAsImage() {
            self.shareImage = img
            self.showShareSheet = true
        } else {
            showToast("生成分享图失败")
        }
    }

    private func showToast(_ msg: String) {
        toastMessage = msg
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if toastMessage == msg {
                toastMessage = nil
            }
        }
    }
}

private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

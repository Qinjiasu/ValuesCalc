import SwiftUI
import UIKit

public struct ContentView: View {
    @EnvironmentObject private var rateService: ExchangeRateService
    @EnvironmentObject private var storeManager: StoreManager

    @State private var rowCodes: [String] = Currency.defaultCodes
    @State private var activeIndex: Int = 0
    @State private var activeExpression: String = ""

    @State private var showCurrencyPicker: Bool = false
    @State private var selectingRowIndex: Int = 0

    @State private var showPaywall: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var shareImage: UIImage? = nil
    @State private var toastMessage: String? = nil

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                // Top header
                topHeader

                // Currency rows
                VStack(spacing: 6) {
                    ForEach(0..<rowCodes.count, id: \.self) { idx in
                        let curr = Currency.find(rowCodes[idx])
                        CurrencyRowView(
                            currency: curr,
                            displayValue: displayValue(for: idx),
                            isActive: idx == activeIndex,
                            onSelectRow: {
                                if activeIndex != idx {
                                    let currentVal = numericValue(for: idx)
                                    activeIndex = idx
                                    activeExpression = currentVal != nil ? String(currentVal!) : ""
                                }
                            },
                            onChangeCurrency: {
                                selectingRowIndex = idx
                                showCurrencyPicker = true
                            }
                        )
                    }
                }
                .padding(.horizontal, 14)

                Spacer(minLength: 4)

                // Keypad
                KeypadView { key in
                    handleKeypad(key)
                }
                .padding(.horizontal, 14)

                // Footer Actions
                HStack(spacing: 10) {
                    Button(action: togglePreset) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("常用预设")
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
            .sheet(isPresented: $showCurrencyPicker) {
                currencyPickerSheet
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
                        .fill(rateService.isLoading ? Color.orange : Color.green)
                        .frame(width: 6, height: 6)

                    Text(rateService.statusMessage)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            HStack(spacing: 8) {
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

                Button(action: {
                    Task {
                        await rateService.fetchRates()
                        showToast("汇率已更新")
                    }
                }) {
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

    private var currencyPickerSheet: some View {
        NavigationStack {
            List(Currency.allCurrencies) { item in
                Button(action: {
                    if !storeManager.isPro && !Currency.defaultCodes.contains(item.code) && !Currency.altCodes.contains(item.code) {
                        showCurrencyPicker = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showPaywall = true
                        }
                        return
                    }
                    rowCodes[selectingRowIndex] = item.code
                    showCurrencyPicker = false
                }) {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(item.color)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Text(item.tag)
                                    .font(.system(size: 13, weight: .black))
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(item.code)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.primary)

                                if !storeManager.isPro && !Currency.defaultCodes.contains(item.code) && !Currency.altCodes.contains(item.code) {
                                    Text("PRO")
                                        .font(.system(size: 9, weight: .black))
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(Color.orange.opacity(0.2))
                                        .foregroundColor(.orange)
                                        .clipShape(Capsule())
                                }
                            }
                            Text(item.name)
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if rowCodes[selectingRowIndex] == item.code {
                            Image(systemName: "checkmark")
                                .foregroundColor(.orange)
                                .font(.system(size: 14, weight: .bold))
                        }
                    }
                }
            }
            .navigationTitle("选择单位")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        showCurrencyPicker = false
                    }
                }
            }
        }
    }

    private func displayValue(for idx: Int) -> String {
        if idx == activeIndex {
            return activeExpression
        }
        guard let activeVal = ExpressionEvaluator.evaluate(activeExpression) else {
            return ""
        }
        let fromCode = rowCodes[activeIndex]
        let toCode = rowCodes[idx]
        guard let converted = rateService.convert(amount: activeVal, from: fromCode, to: toCode) else {
            return ""
        }
        let curr = Currency.find(toCode)
        return ExpressionEvaluator.format(converted, decimalPlaces: curr.decimalPlaces)
    }

    private func numericValue(for idx: Int) -> Double? {
        if idx == activeIndex {
            return ExpressionEvaluator.evaluate(activeExpression)
        }
        let str = displayValue(for: idx)
        return ExpressionEvaluator.evaluate(str)
    }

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

    private func togglePreset() {
        if rowCodes == Currency.defaultCodes {
            rowCodes = Currency.altCodes
            showToast("已切换 OKB / USDT 预设")
        } else {
            rowCodes = Currency.defaultCodes
            showToast("已切回 BTC / SOL / BNB 预设")
        }
    }

    private func triggerShare() {
        let currs = rowCodes.map { Currency.find($0) }
        let values = (0..<rowCodes.count).map { displayValue(for: $0) }
        let card = ShareCardView(rowCurrencies: currs, rowValues: values, activeIndex: activeIndex)
        if let img = MainActor.assumeIsolated({ card.renderAsImage() }) {
            self.shareImage = img
            self.showShareSheet = true
        } else {
            showToast("生成分享图失败")
        }
    }

    private func showToast(_ msg: String) {
        toastMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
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

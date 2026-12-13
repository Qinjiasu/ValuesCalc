import SwiftUI

public struct ProPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var storeManager: StoreManager

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 10) {
                    Image("avatar")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.orange, lineWidth: 2)
                        )
                        .shadow(color: Color.orange.opacity(0.3), radius: 8, x: 0, y: 4)

                    Text("升级到三观计算器 Pro")
                        .font(.system(size: 22, weight: .black))
                        .foregroundColor(.primary)

                    Text("¥6.00 / $0.99 终身版 · 一次买断")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 16)

                VStack(alignment: .leading, spacing: 14) {
                    featureRow(icon: "slider.horizontal.3", title: "任意币种自由自选", desc: "10 个主流币种 + 全球 160+ 法币任意自由组合排列，打造个人专属看板")
                    featureRow(icon: "magnifyingglass", title: "自定义代币实时价", desc: "搜索任意代币（PEPE、ARB、ONDO…）按 CoinGecko 实时价添加")
                    featureRow(icon: "shippingbox", title: "自定义实物锚点", desc: "名称 + Emoji + 单价，把奶茶、显卡、机票都变成你的计价单位")
                    featureRow(icon: "photo.badge.checkmark", title: "高清无水印分享图", desc: "一键导出个性化带图对比海报，支持自定义水印与推特主页直达")
                    featureRow(icon: "person.2.badge.key", title: "支持家人共享", desc: "一次购买，同一个家庭组内所有设备均可直接免费同步解锁")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(18)
                .padding(.horizontal, 16)

                Spacer()

                if let err = storeManager.errorMessage {
                    Text(err)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                VStack(spacing: 12) {
                    Button(action: {
                        Task {
                            let success = await storeManager.purchasePro()
                            if success {
                                dismiss()
                            }
                        }
                    }) {
                        HStack {
                            if storeManager.isPurchasing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("立即以 $0.99 解锁终身版")
                                    .font(.system(size: 16, weight: .bold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                    }
                    .disabled(storeManager.isPurchasing)

                    HStack(spacing: 24) {
                        Button("恢复购买") {
                            Task {
                                await storeManager.restorePurchases()
                                if storeManager.isPro {
                                    dismiss()
                                }
                            }
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)

                        Button("暂不升级") {
                            dismiss()
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") {
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .semibold))
                }
            }
        }
    }

    private func featureRow(icon: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.orange)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)

                Text(desc)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
        }
    }
}

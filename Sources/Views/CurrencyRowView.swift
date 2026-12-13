import SwiftUI

public struct CurrencyRowView: View {
    public let currency: Currency
    public let displayValue: String
    public let isActive: Bool
    public let onSelectRow: () -> Void
    public let onChangeCurrency: () -> Void

    public init(
        currency: Currency,
        displayValue: String,
        isActive: Bool,
        onSelectRow: @escaping () -> Void,
        onChangeCurrency: @escaping () -> Void
    ) {
        self.currency = currency
        self.displayValue = displayValue
        self.isActive = isActive
        self.onSelectRow = onSelectRow
        self.onChangeCurrency = onChangeCurrency
    }

    public var body: some View {
        HStack(spacing: 8) {
            Button(action: onChangeCurrency) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(currency.color)
                        .frame(width: 22, height: 22)
                        .overlay(
                            Text(currency.tag)
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(.white)
                        )

                    Text(currency.code)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.primary)

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 10)
                .frame(width: 106, height: 42)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(11)
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(Color(UIColor.separator).opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(PlainButtonStyle())

            Button(action: onSelectRow) {
                HStack {
                    Spacer()
                    if displayValue.isEmpty {
                        Text("输入金额")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Color(UIColor.placeholderText))
                    } else {
                        Text(displayValue)
                            .font(.system(size: 17, weight: .semibold, design: .monospaced))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 42)
                .frame(maxWidth: .infinity)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(11)
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(isActive ? Color.orange : Color(UIColor.separator).opacity(0.3), lineWidth: isActive ? 2 : 1)
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

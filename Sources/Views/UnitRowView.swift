import SwiftUI

public struct UnitBadge: View {
    public let unit: UnitItem
    public let size: CGFloat

    public init(unit: UnitItem, size: CGFloat = 24) {
        self.unit = unit
        self.size = size
    }

    public var body: some View {
        Group {
            if unit.isEmoji {
                Text(unit.tag)
                    .font(.system(size: size * 0.62))
                    .frame(width: size, height: size)
                    .background(unit.color.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.32))
            } else {
                Circle()
                    .fill(unit.color)
                    .frame(width: size, height: size)
                    .overlay(
                        Text(unit.tag)
                            .font(.system(size: size * 0.48, weight: .black))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    )
            }
        }
    }
}

public struct UnitRowView: View {
    public let unit: UnitItem
    public let displayValue: String
    public let isActive: Bool
    public let isLocked: Bool
    public let onSelectRow: () -> Void
    public let onChangeUnit: () -> Void

    public init(
        unit: UnitItem,
        displayValue: String,
        isActive: Bool,
        isLocked: Bool,
        onSelectRow: @escaping () -> Void,
        onChangeUnit: @escaping () -> Void
    ) {
        self.unit = unit
        self.displayValue = displayValue
        self.isActive = isActive
        self.isLocked = isLocked
        self.onSelectRow = onSelectRow
        self.onChangeUnit = onChangeUnit
    }

    public var body: some View {
        HStack(spacing: 8) {
            Button(action: onChangeUnit) {
                HStack(spacing: 6) {
                    UnitBadge(unit: unit, size: 22)

                    Text(unit.displayLabel)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Spacer(minLength: 0)

                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.orange)
                    } else {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 9)
                .frame(width: 128, height: 42)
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

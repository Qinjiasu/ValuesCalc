import SwiftUI
import UIKit

public struct ShareCardView: View {
    public let rowUnits: [UnitItem]
    public let rowValues: [String]
    public let activeIndex: Int

    public init(rowUnits: [UnitItem], rowValues: [String], activeIndex: Int) {
        self.rowUnits = rowUnits
        self.rowValues = rowValues
        self.activeIndex = activeIndex
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                Image("avatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.orange, lineWidth: 2)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text("三观计算器")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(.primary)

                    Text("𝕏 @Qgg1688 · " + formattedDate)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            VStack(spacing: 8) {
                ForEach(0..<rowUnits.count, id: \.self) { idx in
                    let unit = rowUnits[idx]
                    let val = idx < rowValues.count ? rowValues[idx] : "0"
                    let isAct = (idx == activeIndex)

                    HStack {
                        HStack(spacing: 8) {
                            UnitBadge(unit: unit, size: 22)

                            Text(unit.displayLabel + " · " + unit.name)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }

                        Spacer(minLength: 8)

                        Text(val.isEmpty ? "0" : val)
                            .font(.system(size: 16, weight: .semibold, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color(UIColor.secondarySystemGroupedBackground))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isAct ? Color.orange : Color(UIColor.separator).opacity(0.3), lineWidth: isAct ? 1.5 : 1)
                    )
                }
            }
        }
        .padding(18)
        .frame(width: 360)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: Date())
    }

    @MainActor
    public func renderAsImage() -> UIImage? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 3.0
        return renderer.uiImage
    }
}

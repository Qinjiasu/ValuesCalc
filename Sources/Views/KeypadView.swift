import SwiftUI
import UIKit

public struct KeypadView: View {
    public let onKey: (String) -> Void

    private let generator = UIImpactFeedbackGenerator(style: .light)

    public init(onKey: @escaping (String) -> Void) {
        self.onKey = onKey
    }

    public var body: some View {
        VStack(spacing: 7) {
            HStack(spacing: 7) {
                keyButton("C", role: .operation)
                keyButton("⌫", rawKey: "BACK", role: .operation)
                keyButton("×", rawKey: "*", role: .operation)
                keyButton("÷", rawKey: "/", role: .operation)
            }
            HStack(spacing: 7) {
                keyButton("7")
                keyButton("8")
                keyButton("9")
                keyButton("−", rawKey: "-", role: .operation)
            }
            HStack(spacing: 7) {
                keyButton("4")
                keyButton("5")
                keyButton("6")
                keyButton("+", role: .operation)
            }
            HStack(spacing: 7) {
                keyButton("1")
                keyButton("2")
                keyButton("3")
                keyButton(".")
            }
            HStack(spacing: 7) {
                keyButton("0")
                keyButton("00")
                keyButton("=", role: .equals, span: 2)
            }
        }
    }

    private enum KeyRole {
        case normal, operation, equals
    }

    private func keyButton(_ label: String, rawKey: String? = nil, role: KeyRole = .normal, span: Int = 1) -> some View {
        Button(action: {
            generator.impactOccurred()
            onKey(rawKey ?? label)
        }) {
            Text(label)
                .font(.system(size: role == .operation ? 20 : 19, weight: role == .equals ? .heavy : .bold, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(background(for: role))
                .foregroundColor(foreground(for: role))
                .cornerRadius(11)
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(borderColor(for: role), lineWidth: 1)
                )
        }
        .buttonStyle(KeypadButtonStyle())
        .frame(maxWidth: span == 2 ? .infinity : nil)
    }

    private func background(for role: KeyRole) -> Color {
        switch role {
        case .normal:
            return Color(UIColor.secondarySystemGroupedBackground)
        case .operation:
            return Color(UIColor.tertiarySystemGroupedBackground)
        case .equals:
            return Color.orange
        }
    }

    private func foreground(for role: KeyRole) -> Color {
        switch role {
        case .normal:
            return Color.primary
        case .operation:
            return Color.orange
        case .equals:
            return Color.white
        }
    }

    private func borderColor(for role: KeyRole) -> Color {
        switch role {
        case .normal, .operation:
            return Color(UIColor.separator).opacity(0.3)
        case .equals:
            return Color.orange
        }
    }
}

private struct KeypadButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

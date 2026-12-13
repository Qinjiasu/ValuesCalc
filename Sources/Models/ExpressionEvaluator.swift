import Foundation

public struct ExpressionEvaluator {
    public static func evaluate(_ expr: String) -> Double? {
        if expr.isEmpty { return nil }
        var clean = expr.replacingOccurrences(of: " ", with: "")
        clean = clean.replacingOccurrences(of: ",", with: "")
        while let last = clean.last, "+-*/.".contains(last) {
            clean.removeLast()
        }
        if clean.isEmpty { return nil }

        var tokens: [Any] = []
        var i = clean.startIndex
        while i < clean.endIndex {
            let ch = clean[i]
            if ch.isNumber || ch == "." {
                var numStr = ""
                while i < clean.endIndex && (clean[i].isNumber || clean[i] == ".") {
                    numStr.append(clean[i])
                    i = clean.index(after: i)
                }
                guard let val = Double(numStr) else { return nil }
                tokens.append(val)
            } else if "+-*/".contains(ch) {
                tokens.append(String(ch))
                i = clean.index(after: i)
            } else {
                i = clean.index(after: i)
            }
        }
        if tokens.isEmpty { return nil }

        // Handle leading +/-
        if let firstStr = tokens.first as? String {
            if firstStr == "-" {
                tokens.removeFirst()
                guard let num = tokens.first as? Double else { return nil }
                tokens[0] = -num
            } else if firstStr == "+" {
                tokens.removeFirst()
            }
        }

        // First pass: * and /
        var stack: [Any] = []
        var idx = 0
        while idx < tokens.count {
            let token = tokens[idx]
            if let op = token as? String, (op == "*" || op == "/"), let prev = stack.last as? Double, idx + 1 < tokens.count, let next = tokens[idx + 1] as? Double {
                _ = stack.popLast()
                if op == "/" && next == 0 { return nil }
                stack.append(op == "*" ? prev * next : prev / next)
                idx += 2
            } else {
                stack.append(token)
                idx += 1
            }
        }

        // Second pass: + and -
        guard let first = stack.first as? Double else { return nil }
        var result = first
        var j = 1
        while j < stack.count {
            guard let op = stack[j] as? String, j + 1 < stack.count, let rhs = stack[j + 1] as? Double else { break }
            if op == "+" {
                result += rhs
            } else if op == "-" {
                result -= rhs
            }
            j += 2
        }

        return result >= 0 && result.isFinite ? result : nil
    }

    public static func format(_ val: Double?, decimalPlaces: Int) -> String {
        guard let val = val else { return "" }
        if val == 0 { return "0" }
        var dp = decimalPlaces
        if val > 0 && val < 0.001 {
            dp = max(decimalPlaces, 6)
        } else if val >= 1000 && decimalPlaces > 2 {
            dp = 2
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = dp
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: val)) ?? String(format: "%.\(dp)f", val)
    }
}

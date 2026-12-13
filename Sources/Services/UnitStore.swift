import Foundation
import Combine

@MainActor
public final class UnitStore: ObservableObject {
    @Published public private(set) var customUnits: [UnitItem] = []
    @Published public private(set) var rowCodes: [String] = UnitCatalog.defaultRowCodes

    private let defaults: UserDefaults
    private static let customKey = "vc_custom_units"
    private static let rowsKey = "vc_row_codes"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.customUnits = Self.loadCustomUnits(from: defaults)
        if let saved = defaults.stringArray(forKey: Self.rowsKey) {
            self.rowCodes = Self.normalized(saved)
        }
    }

    public var allUnits: [UnitItem] {
        UnitCatalog.builtins + customUnits
    }

    public func units(in category: UnitCategory) -> [UnitItem] {
        allUnits.filter { $0.category == category }
    }

    public func unit(for code: String) -> UnitItem {
        allUnits.first { $0.code == code } ?? UnitCatalog.placeholder(code: code)
    }

    public func isFree(_ unit: UnitItem) -> Bool {
        !unit.isCustom && UnitCatalog.freeCodes.contains(unit.code)
    }

    public func upsert(_ unit: UnitItem) {
        if let index = customUnits.firstIndex(where: { $0.code == unit.code }) {
            customUnits[index] = unit
        } else {
            customUnits.append(unit)
        }
        persistCustomUnits()
    }

    public func removeCustom(code: String) {
        customUnits.removeAll { $0.code == code }
        persistCustomUnits()
    }

    public func setRow(code: String, at index: Int) {
        guard rowCodes.indices.contains(index) else { return }
        rowCodes[index] = code
        persistRowCodes()
    }

    public func applyPreset(_ codes: [String]) {
        rowCodes = Self.normalized(codes)
        persistRowCodes()
    }

    private func persistCustomUnits() {
        guard let data = try? JSONEncoder().encode(customUnits) else { return }
        defaults.set(data, forKey: Self.customKey)
    }

    private func persistRowCodes() {
        defaults.set(rowCodes, forKey: Self.rowsKey)
    }

    private static func loadCustomUnits(from defaults: UserDefaults) -> [UnitItem] {
        guard let data = defaults.data(forKey: customKey),
              let units = try? JSONDecoder().decode([UnitItem].self, from: data) else {
            return []
        }
        return units
    }

    private static func normalized(_ codes: [String]) -> [String] {
        var result = Array(codes.prefix(UnitCatalog.rowCodeCount))
        while result.count < UnitCatalog.rowCodeCount {
            let fallback = UnitCatalog.defaultRowCodes[min(result.count, UnitCatalog.defaultRowCodes.count - 1)]
            result.append(fallback)
        }
        return result
    }
}

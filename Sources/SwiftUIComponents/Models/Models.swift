import SwiftUI

/// Shared value models used across components. All are `Identifiable`
/// and `Equatable` so they work directly in `ForEach`, lists and diffing.

public struct StatItem: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let value: String
    public let delta: String?
    public let isPositive: Bool
    public init(id: String = UUID().uuidString, title: String, value: String,
                delta: String? = nil, isPositive: Bool = true) {
        self.id = id; self.title = title; self.value = value
        self.delta = delta; self.isPositive = isPositive
    }
}

public struct ListRowItem: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let systemImage: String?
    public let trailingText: String?
    public let badgeCount: Int
    public init(id: String = UUID().uuidString, title: String, subtitle: String? = nil,
                systemImage: String? = nil, trailingText: String? = nil, badgeCount: Int = 0) {
        self.id = id; self.title = title; self.subtitle = subtitle
        self.systemImage = systemImage; self.trailingText = trailingText
        self.badgeCount = badgeCount
    }
}

public struct ChipItem: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let systemImage: String?
    public init(id: String = UUID().uuidString, title: String, systemImage: String? = nil) {
        self.id = id; self.title = title; self.systemImage = systemImage
    }
}

public enum ToastStyle: Equatable {
    case success, error, info, warning
    public var systemImage: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.octagon.fill"
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }
    public var color: Color {
        switch self {
        case .success: return AppTheme.success
        case .error: return AppTheme.danger
        case .info: return AppTheme.info
        case .warning: return AppTheme.warning
        }
    }
}

public struct ToastItem: Identifiable, Equatable {
    public let id = UUID()
    public let message: String
    public let style: ToastStyle
    public init(message: String, style: ToastStyle = .success) {
        self.message = message; self.style = style
    }
    public static func == (lhs: ToastItem, rhs: ToastItem) -> Bool { lhs.id == rhs.id }
}

public enum BannerStyle: Equatable {
    case info, success, warning, error
    public var color: Color {
        switch self {
        case .info: return AppTheme.info
        case .success: return AppTheme.success
        case .warning: return AppTheme.warning
        case .error: return AppTheme.danger
        }
    }
    public var systemImage: String {
        switch self {
        case .info: return "info.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.octagon.fill"
        }
    }
}

/// Pure validation helpers, unit-tested in the test target.
public enum Validators {
    public static func isValidEmail(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        let domainParts = parts[1].split(separator: ".", omittingEmptySubsequences: false)
        return !parts[0].hasPrefix(".") && !parts[0].hasSuffix(".")
            && domainParts.count >= 2 && domainParts.allSatisfy { !$0.isEmpty }
            && (domainParts.last?.count ?? 0) >= 2
            && !trimmed.contains(where: { $0.isWhitespace })
    }

    /// Indian mobile: optional +91 / 91 / 0 prefix, then 10 digits starting 6-9.
    public static func isValidIndianMobile(_ value: String) -> Bool {
        // Reject letters outright: digit-stripping alone would accept
        // "call 9876543210". Only ASCII digits count as a phone number.
        let allowed = CharacterSet(charactersIn: "+0123456789 -")
        guard value.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return false }
        var digits = value.filter { $0.isASCII && $0.isNumber }
        if digits.hasPrefix("91"), digits.count == 12 { digits = String(digits.dropFirst(2)) }
        if digits.hasPrefix("0"), digits.count == 11 { digits = String(digits.dropFirst()) }
        guard digits.count == 10, let first = digits.first else { return false }
        return "6789".contains(first)
    }

    public static func passwordIssues(_ value: String, minimumLength: Int = 8) -> [String] {
        let minimum = max(minimumLength, 1)
        var issues: [String] = []
        if value.count < minimum { issues.append("Use at least \(minimum) characters") }
        if !value.contains(where: \.isNumber) { issues.append("Add a number") }
        if !value.contains(where: { $0.isLetter }) { issues.append("Add a letter") }
        return issues
    }

    public static func isValidAmount(_ value: String, maximum: Double? = nil) -> Bool {
        // Strict: digits, grouping commas, at most two decimals. Double()
        // alone would accept "inf", "1e5" and "nan" spellings as money.
        let cleaned = value.replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        let parts = cleaned.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 1 || parts.count == 2,
              !parts[0].isEmpty, parts[0].allSatisfy({ $0.isASCII && $0.isNumber }),
              parts.count == 1 || (1...2).contains(parts[1].count)
                  && parts[1].allSatisfy({ $0.isASCII && $0.isNumber }),
              let amount = Double(cleaned), amount.isFinite, amount > 0 else { return false }
        if let maximum, !maximum.isFinite || amount > maximum { return false }
        return true
    }
}

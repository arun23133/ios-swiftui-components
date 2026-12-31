import SwiftUI

/// Design tokens for the component library.
///
/// Two ways to theme:
/// 1. Use the static `AppTheme` tokens (zero setup).
/// 2. Inject a custom `Theme` through the environment and read it with
///    `@Environment(\.appTheme)`. Components that accept explicit colours
///    always honour the explicit value over the theme.
public enum AppTheme {
    public static let primary = Color(red: 0.15, green: 0.39, blue: 0.92)
    public static let primaryDark = Color(red: 0.08, green: 0.24, blue: 0.62)
    public static let accent = Color(red: 0.98, green: 0.55, blue: 0.12)
    public static let success = Color(red: 0.13, green: 0.65, blue: 0.35)
    public static let warning = Color(red: 0.85, green: 0.58, blue: 0.05)
    public static let danger = Color(red: 0.85, green: 0.22, blue: 0.22)
    public static let info = Color(red: 0.10, green: 0.55, blue: 0.80)
    public static let surface = Color(.secondarySystemBackground)
    public static let background = Color(.systemBackground)
    public static let separator = Color(.separator)
    public static let cornerRadius: CGFloat = 16
    public static let smallRadius: CGFloat = 10
    public static let spacing: CGFloat = 16
    public enum Space {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 16
        public static let lg: CGFloat = 24
        public static let xl: CGFloat = 32
    }
    public static let minTapTarget: CGFloat = 44
}

/// A value-type theme that can be swapped at runtime (brand variants,
/// white-label builds, previews).
public struct Theme: Equatable {
    public var primary: Color
    public var accent: Color
    public var success: Color
    public var danger: Color
    public var cornerRadius: CGFloat
    public var spacing: CGFloat
    public init(primary: Color = AppTheme.primary, accent: Color = AppTheme.accent,
                success: Color = AppTheme.success, danger: Color = AppTheme.danger,
                cornerRadius: CGFloat = AppTheme.cornerRadius,
                spacing: CGFloat = AppTheme.spacing) {
        self.primary = primary; self.accent = accent; self.success = success
        self.danger = danger; self.cornerRadius = cornerRadius; self.spacing = spacing
    }
    public static let standard = Theme()
    public static let teal = Theme(primary: Color(red: 0.04, green: 0.48, blue: 0.48),
                                   accent: Color(red: 0.96, green: 0.62, blue: 0.10))
    public static let violet = Theme(primary: Color(red: 0.49, green: 0.23, blue: 0.93),
                                     accent: Color(red: 0.98, green: 0.55, blue: 0.12))
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = Theme.standard
}

public extension EnvironmentValues {
    var appTheme: Theme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

public extension View {
    /// Inject a custom theme: `ContentView().appTheme(.teal)`
    func appTheme(_ theme: Theme) -> some View { environment(\.appTheme, theme) }
}

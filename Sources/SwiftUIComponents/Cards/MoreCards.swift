import SwiftUI

/// Card with a title, body and a tappable footer action.
public struct ActionCard: View {
    public let title: String
    public let message: String
    public let actionTitle: String
    public let action: () -> Void
    public init(title: String, message: String, actionTitle: String,
                action: @escaping () -> Void) {
        self.title = title; self.message = message
        self.actionTitle = actionTitle; self.action = action
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
            LinkButton(title: actionTitle, action: action)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// Gradient balance / hero card, common in fintech and travel apps.
public struct GradientCard: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    public let value: String
    public var subtitle: String?
    /// Nil (the default) follows the injected theme; pass explicit
    /// colours to override. An empty array also falls back to the theme.
    public var colors: [Color]?
    public init(title: String, value: String, subtitle: String? = nil,
                colors: [Color]? = nil) {
        self.title = title; self.value = value; self.subtitle = subtitle; self.colors = colors
    }
    private var gradientColors: [Color] {
        if let colors, !colors.isEmpty { return colors }
        return [theme.primary, AppTheme.primaryDark]
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline).foregroundStyle(.white.opacity(0.8))
            Text(value).font(.largeTitle.bold()).foregroundStyle(.white)
            if let subtitle {
                Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

/// Grid of stat cards from models — two columns by default.
public struct StatGrid: View {
    public let items: [StatItem]
    public var columns: Int = 2
    public init(items: [StatItem], columns: Int = 2) {
        self.items = items; self.columns = min(max(columns, 1), 6)
    }
    public var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: columns),
                  spacing: 12) {
            ForEach(items) { item in
                StatCard(title: item.title, value: item.value,
                         delta: item.delta, isPositive: item.isPositive)
            }
        }
    }
}

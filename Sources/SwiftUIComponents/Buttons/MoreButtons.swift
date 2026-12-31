import SwiftUI

/// Destructive action button (delete, log out). Pair with a confirmation dialog.
public struct DestructiveButton: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    public var systemImage: String?
    public let action: () -> Void
    public init(title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title; self.systemImage = systemImage; self.action = action
    }
    public var body: some View {
        Button(role: .destructive, action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
            .foregroundStyle(theme.danger)
            .background(theme.danger.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        }
        .accessibilityLabel(title)
    }
}

/// Circular floating action button for the primary screen action.
public struct FloatingActionButton: View {
    @Environment(\.appTheme) private var theme
    public let systemImage: String
    public let accessibilityLabel: String
    public let action: () -> Void
    public init(systemImage: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }
    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage).font(.title3.bold()).foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(theme.primary).clipShape(Circle())
                .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
        }
        .accessibilityLabel(accessibilityLabel)
    }
}

/// Text link button with an optional trailing chevron.
public struct LinkButton: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    public let action: () -> Void
    public init(title: String, action: @escaping () -> Void) {
        self.title = title; self.action = action
    }
    public var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title).fontWeight(.semibold)
                Image(systemName: "chevron.right").font(.caption.bold())
            }
            .foregroundStyle(theme.primary)
            .frame(minHeight: AppTheme.minTapTarget)
        }
        .accessibilityLabel(title)
    }
}

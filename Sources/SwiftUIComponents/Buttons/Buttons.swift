import SwiftUI

public struct PrimaryButton: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    public var systemImage: String?
    public var isLoading: Bool = false
    public var isEnabled: Bool = true
    public let action: () -> Void

    public init(title: String, systemImage: String? = nil, isLoading: Bool = false,
                isEnabled: Bool = true, action: @escaping () -> Void) {
        self.title = title; self.systemImage = systemImage
        self.isLoading = isLoading; self.isEnabled = isEnabled; self.action = action
    }
    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading { ProgressView().tint(.white) }
                else if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
            .foregroundStyle(.white)
            .background(isEnabled ? theme.primary : Color.gray.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius))
        }
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
    }
}

public struct SecondaryButton: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    public let action: () -> Void
    public init(title: String, action: @escaping () -> Void) { self.title = title; self.action = action }
    public var body: some View {
        Button(action: action) {
            Text(title).fontWeight(.semibold)
                .frame(maxWidth: .infinity).padding(.vertical, 14)
                .foregroundStyle(theme.primary)
                .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius)
                    .stroke(theme.primary, lineWidth: 1.5))
                .contentShape(Rectangle())
        }
    }
}

public struct IconButton: View {
    public let systemImage: String
    public let accessibilityLabel: String
    public let action: () -> Void
    public init(systemImage: String, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemImage = systemImage; self.accessibilityLabel = accessibilityLabel; self.action = action
    }
    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage).font(.headline)
                .frame(width: 44, height: 44)
                .background(AppTheme.surface).clipShape(Circle())
        }
        .accessibilityLabel(accessibilityLabel)
    }
}

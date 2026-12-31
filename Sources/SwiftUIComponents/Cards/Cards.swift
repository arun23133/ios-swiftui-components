import SwiftUI

public struct InfoCard: View {
    @Environment(\.appTheme) private var theme
    public let title: String; public let message: String; public var systemImage: String = "info.circle"
    public init(title: String, message: String, systemImage: String = "info.circle") {
        self.title = title; self.message = message; self.systemImage = systemImage
    }
    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage).foregroundStyle(theme.primary).font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(message).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding().background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

public struct StatCard: View {
    public let title: String; public let value: String
    public var delta: String?; public var isPositive: Bool = true
    public init(title: String, value: String, delta: String? = nil, isPositive: Bool = true) {
        self.title = title; self.value = value; self.delta = delta; self.isPositive = isPositive
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased()).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title2.bold())
            if let delta {
                Label(delta, systemImage: isPositive ? "arrow.up.right" : "arrow.down.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isPositive ? AppTheme.success : AppTheme.danger)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding()
        .background(AppTheme.surface).clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}

public struct ProfileCard: View {
    @Environment(\.appTheme) private var theme
    public let name: String; public let subtitle: String; public var initials: String
    public init(name: String, subtitle: String, initials: String) {
        self.name = name; self.subtitle = subtitle; self.initials = initials
    }
    public var body: some View {
        HStack(spacing: 12) {
            Text(initials).font(.headline).foregroundStyle(.white)
                .frame(width: 52, height: 52).background(theme.primary).clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(); Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }.padding().background(AppTheme.surface)
         .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

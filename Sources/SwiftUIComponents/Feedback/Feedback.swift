import SwiftUI

/// Inline banner for persistent messages (offline, maintenance, tips).
public struct BannerView: View {
    public let message: String
    public var style: BannerStyle = .info
    public var onDismiss: (() -> Void)?
    public init(message: String, style: BannerStyle = .info, onDismiss: (() -> Void)? = nil) {
        self.message = message; self.style = style; self.onDismiss = onDismiss
    }
    public var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: style.systemImage).foregroundStyle(style.color)
            Text(message).font(.subheadline).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark").font(.caption.bold())
                        .frame(width: AppTheme.minTapTarget, height: AppTheme.minTapTarget)
                        .contentShape(Rectangle())
                }
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Dismiss message")
            }
        }
        .padding(12)
        .background(style.color.opacity(0.12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(style.color.opacity(0.35), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}

/// Full-area empty state with an optional call to action.
public struct EmptyStateView: View {
    public let title: String
    public let message: String
    public var systemImage: String = "tray"
    public var actionTitle: String?
    public var action: (() -> Void)?
    public init(title: String, message: String, systemImage: String = "tray",
                actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title; self.message = message; self.systemImage = systemImage
        self.actionTitle = actionTitle; self.action = action
    }
    public var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 44)).foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(title).font(.headline).multilineTextAlignment(.center)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action).frame(maxWidth: 260)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

/// Error state with retry — distinct from empty so users know to act.
public struct ErrorStateView: View {
    public let message: String
    public var onRetry: (() -> Void)?
    public init(message: String, onRetry: (() -> Void)? = nil) {
        self.message = message; self.onRetry = onRetry
    }
    public var body: some View {
        EmptyStateView(title: "Something went wrong", message: message,
                       systemImage: "exclamationmark.triangle",
                       actionTitle: onRetry == nil ? nil : "Try again", action: onRetry)
    }
}

/// Transient toast. Attach with `.toast($item)`; auto-dismisses and
/// announces itself to VoiceOver.
public struct ToastView: View {
    public let item: ToastItem
    public init(item: ToastItem) { self.item = item }
    public var body: some View {
        HStack(spacing: 10) {
            Image(systemName: item.style.systemImage).foregroundStyle(item.style.color)
            Text(item.message).font(.subheadline.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(.regularMaterial)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(item.message)
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var item: ToastItem?
    var duration: Double
    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let item {
                ToastView(item: item)
                    .padding(.horizontal, 16).padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: item.id) {
                        let seconds = duration.isFinite ? min(max(duration, 0.5), 30) : 2.8
                        do {
                            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                        } catch {
                            return // superseded by a newer toast: never clear it
                        }
                        if self.item?.id == item.id {
                            withAnimation { self.item = nil }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: item?.id)
    }
}

public extension View {
    /// `content.toast($toast)` — set `toast = ToastItem(message: "Saved")` to show.
    func toast(_ item: Binding<ToastItem?>, duration: Double = 2.8) -> some View {
        modifier(ToastModifier(item: item, duration: duration))
    }
}

/// Small count badge, e.g. on a tab or bell icon. Hides at zero.
public struct BadgeView: View {
    public let count: Int
    public init(count: Int) { self.count = count }
    public var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(.caption2.bold()).foregroundStyle(.white)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(AppTheme.danger).clipShape(Capsule())
                .accessibilityLabel("\(count) unread")
        }
    }
}

/// Determinate progress ring with a centred percentage.
public struct ProgressRing: View {
    public let progress: Double // 0...1, clamped
    public var size: CGFloat = 72
    public var color: Color = AppTheme.primary
    public init(progress: Double, size: CGFloat = 72, color: Color = AppTheme.primary) {
        self.progress = progress.isFinite ? min(max(progress, 0), 1) : 0
        self.size = max(size, 24); self.color = color
    }
    public var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.15), lineWidth: 8)
            Circle().trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int((progress * 100).rounded()))%").font(.caption.bold())
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Progress \(Int((progress * 100).rounded())) percent")
    }
}

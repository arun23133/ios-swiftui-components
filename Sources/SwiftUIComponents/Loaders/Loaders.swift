import SwiftUI

public struct ShimmerView: View {
    @State private var phase: CGFloat = -1
    public init() {}
    public var body: some View {
        RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.18))
            .overlay(GeometryReader { geo in
                LinearGradient(colors: [.clear, .white.opacity(0.45), .clear],
                               startPoint: .leading, endPoint: .trailing)
                    .offset(x: phase * geo.size.width)
            })
            .clipped()
            .onAppear { withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { phase = 1 } }
            .accessibilityHidden(true)
    }
}

public struct SkeletonCard: View {
    public init() {}
    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ShimmerView().frame(height: 18).frame(maxWidth: 160)
            ShimmerView().frame(height: 14)
            ShimmerView().frame(height: 14).frame(maxWidth: 220)
        }.padding().background(AppTheme.surface)
         .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

public struct LoadingOverlay: View {
    public var message: String = "Loading…"
    public init(message: String = "Loading…") { self.message = message }
    public var body: some View {
        VStack(spacing: 12) { ProgressView(); Text(message).font(.subheadline).foregroundStyle(.secondary) }
            .padding(24).background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
}

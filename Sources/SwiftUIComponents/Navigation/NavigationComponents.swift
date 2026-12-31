import SwiftUI

/// Initials avatar with a deterministic colour from the name.
public struct AvatarView: View {
    public let name: String
    public var size: CGFloat = 44
    public init(name: String, size: CGFloat = 44) { self.name = name; self.size = size }
    private var initials: String {
        name.split(whereSeparator: { $0.isWhitespace }).prefix(2)
            .compactMap(\.first).map(String.init).joined().uppercased()
    }
    private var color: Color {
        let palette: [Color] = [AppTheme.primary, AppTheme.accent, AppTheme.success,
                                Color.purple, Color.teal, Color.pink]
        let hash = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return palette[hash % palette.count]
    }
    public var body: some View {
        Text(initials.isEmpty ? "?" : initials)
            .font(.headline).foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color).clipShape(Circle())
            .accessibilityLabel(name)
    }
}

/// Tappable settings/list row with icon, subtitle, badge and chevron.
public struct ListRow: View {
    @Environment(\.appTheme) private var theme
    public let item: ListRowItem
    public var showsChevron: Bool = true
    public var action: (() -> Void)?
    public init(item: ListRowItem, showsChevron: Bool = true, action: (() -> Void)? = nil) {
        self.item = item; self.showsChevron = showsChevron; self.action = action
    }
    public var body: some View {
        Button { action?() } label: {
            HStack(spacing: 12) {
                if let systemImage = item.systemImage {
                    Image(systemName: systemImage).foregroundStyle(theme.primary)
                        .frame(width: 28, height: 28)
                        .background(theme.primary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title).foregroundStyle(.primary)
                    if let subtitle = item.subtitle {
                        Text(subtitle).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let trailingText = item.trailingText {
                    Text(trailingText).font(.subheadline).foregroundStyle(.secondary)
                }
                BadgeView(count: item.badgeCount)
                if showsChevron && action != nil {
                    Image(systemName: "chevron.right").font(.caption.bold())
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
        .accessibilityElement(children: .combine)
    }
}

/// Horizontally scrolling single-select chips (filters, categories).
public struct ChipSelector: View {
    @Environment(\.appTheme) private var theme
    public let items: [ChipItem]
    @Binding public var selectedID: String?
    public init(items: [ChipItem], selectedID: Binding<String?>) {
        self.items = items; self._selectedID = selectedID
    }
    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items) { item in
                    let selected = selectedID == item.id
                    Button {
                        selectedID = selected ? nil : item.id
                    } label: {
                        HStack(spacing: 6) {
                            if let systemImage = item.systemImage { Image(systemName: systemImage) }
                            Text(item.title)
                        }
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: AppTheme.minTapTarget)
                        .foregroundStyle(selected ? .white : .primary)
                        .background(selected ? theme.primary : AppTheme.surface)
                        .clipShape(Capsule())
                    }
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }.padding(.horizontal, 2)
        }
    }
}

/// Segmented control with string options (wraps the system picker,
/// keeps the API identical across screens).
public struct SegmentedSelector: View {
    public let options: [String]
    @Binding public var selection: Int
    public init(options: [String], selection: Binding<Int>) {
        self.options = options; self._selection = selection
        if !options.isEmpty {
            selection.wrappedValue = min(max(selection.wrappedValue, 0), options.count - 1)
        }
    }
    public var body: some View {
        Picker("", selection: $selection) {
            ForEach(options.indices, id: \.self) { index in
                Text(options[index]).tag(index)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Choose an option")
    }
}

/// Horizontal step indicator for multi-step flows (checkout, onboarding).
public struct StepIndicator: View {
    @Environment(\.appTheme) private var theme
    public let steps: [String]
    public let currentIndex: Int
    public init(steps: [String], currentIndex: Int) {
        self.steps = steps
        self.currentIndex = min(max(currentIndex, 0), max(steps.count - 1, 0))
    }
    public var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(steps.indices, id: \.self) { index in
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(index <= currentIndex ? theme.primary : AppTheme.surface)
                            .frame(width: 30, height: 30)
                        if index < currentIndex {
                            Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                        } else {
                            Text("\(index + 1)").font(.caption.bold())
                                .foregroundStyle(index == currentIndex ? .white : .secondary)
                        }
                    }
                    Text(steps[index]).font(.caption2)
                        .foregroundStyle(index == currentIndex ? .primary : .secondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                if index < steps.count - 1 {
                    Rectangle()
                        .fill(index < currentIndex ? theme.primary : AppTheme.separator)
                        .frame(height: 2)
                        .padding(.top, 14)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(steps.isEmpty ? "No steps"
            : "Step \(currentIndex + 1) of \(steps.count): \(steps[currentIndex])")
    }
}

/// Star rating, display or interactive.
public struct RatingView: View {
    @Binding public var rating: Int
    public var maximum: Int = 5
    public var isInteractive: Bool = true
    public init(rating: Binding<Int>, maximum: Int = 5, isInteractive: Bool = true) {
        self._rating = rating; self.maximum = min(max(maximum, 1), 10)
        self.isInteractive = isInteractive
    }
    public var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maximum, id: \.self) { star in
                Button { if isInteractive { rating = star } } label: {
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: AppTheme.minTapTarget, height: AppTheme.minTapTarget)
                        .contentShape(Rectangle())
                }
                .disabled(!isInteractive)
                .accessibilityLabel("\(star) star\(star == 1 ? "" : "s")")
                .accessibilityAddTraits(star == rating ? .isSelected : [])
            }
        }
    }
}

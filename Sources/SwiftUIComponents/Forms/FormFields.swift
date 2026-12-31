import SwiftUI

public struct LabeledTextField: View {
    public let label: String; public let placeholder: String
    @Binding public var text: String
    public var error: String?
    public var keyboardType: UIKeyboardType = .default
    public init(label: String, placeholder: String, text: Binding<String>,
                error: String? = nil, keyboardType: UIKeyboardType = .default) {
        self.label = label; self.placeholder = placeholder; self._text = text
        self.error = error; self.keyboardType = keyboardType
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold))
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType).autocorrectionDisabled()
                .accessibilityLabel(label)
                .padding(12).background(AppTheme.surface)
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .stroke(error == nil ? Color.clear : AppTheme.danger, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            if let error {
                Text(error).font(.caption).foregroundStyle(AppTheme.danger)
                    .accessibilityLabel("Error: \(error)")
            }
        }
    }
}

public struct LabeledSecureField: View {
    public let label: String; @Binding public var text: String
    @State private var isVisible = false
    public init(label: String, text: Binding<String>) { self.label = label; self._text = text }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold))
            HStack {
                if isVisible { TextField(label, text: $text) } else { SecureField(label, text: $text) }
                Button { isVisible.toggle() } label: {
                    Image(systemName: isVisible ? "eye.slash" : "eye")
                }.accessibilityLabel(isVisible ? "Hide password" : "Show password")
            }.padding(12).background(AppTheme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

public struct SearchBar: View {
    @Binding public var text: String
    public var placeholder: String = "Search"
    public init(text: Binding<String>, placeholder: String = "Search") { self._text = text; self.placeholder = placeholder }
    public var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(placeholder, text: $text).autocorrectionDisabled()
                .accessibilityLabel(placeholder)
            if !text.isEmpty {
                Button { text = "" } label: { Image(systemName: "xmark.circle.fill") }
                    .foregroundStyle(.secondary).accessibilityLabel("Clear search")
            }
        }.padding(12).background(AppTheme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

public struct ToggleRow: View {
    public let title: String; public var subtitle: String?
    @Binding public var isOn: Bool
    public init(title: String, subtitle: String? = nil, isOn: Binding<Bool>) {
        self.title = title; self.subtitle = subtitle; self._isOn = isOn
    }
    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if let subtitle { Text(subtitle).font(.caption).foregroundStyle(.secondary) }
            }
            Spacer()
            Toggle(title, isOn: $isOn).labelsHidden().accessibilityLabel(title)
        }.padding(.vertical, 6)
    }
}

import SwiftUI

/// One-time-code entry: N boxes backed by a single hidden text field,
/// so paste, SMS autofill and VoiceOver all keep working.
public struct OTPField: View {
    @Environment(\.appTheme) private var theme
    @Binding public var code: String
    public var length: Int = 6
    @FocusState private var focused: Bool
    public init(code: Binding<String>, length: Int = 6) {
        self._code = code; self.length = min(max(length, 1), 12)
    }
    public var body: some View {
        ZStack {
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focused)
                .opacity(0.01)
                .onChange(of: code) { newValue in
                    code = String(newValue.filter { $0.isASCII && $0.isNumber }.prefix(length))
                }
                .accessibilityLabel("One-time code, \(code.count) of \(length) digits entered")
            HStack(spacing: 10) {
                ForEach(0..<length, id: \.self) { index in
                    let digits = Array(code)
                    Text(index < digits.count ? String(digits[index]) : "–")
                        .font(.title3.bold())
                        .frame(width: 44, height: 52)
                        .background(AppTheme.surface)
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .stroke(index == code.count && focused ? theme.primary : Color.clear,
                                    lineWidth: 2))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true) // boxes are decoration; the field speaks
        }
        .onTapGesture { focused = true }
    }
}

/// Currency amount field with a ₹ prefix and live validation message.
public struct AmountField: View {
    public let label: String
    @Binding public var text: String
    public var maximum: Double?
    public var currencySymbol: String = "₹"
    public init(label: String, text: Binding<String>, maximum: Double? = nil,
                currencySymbol: String = "₹") {
        self.label = label; self._text = text
        self.maximum = maximum; self.currencySymbol = currencySymbol
    }
    private var error: String? {
        guard !text.isEmpty else { return nil }
        if !Validators.isValidAmount(text) { return "Enter an amount greater than zero" }
        if let maximum, !Validators.isValidAmount(text, maximum: maximum) {
            return "Amount is more than your balance (\(maximum.asINR))"
        }
        return nil
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold))
            HStack(spacing: 6) {
                Text(currencySymbol).font(.headline).foregroundStyle(.secondary)
                TextField("0", text: $text)
                    .keyboardType(.decimalPad)
                    .font(.title3.bold())
            }
            .padding(12).background(AppTheme.surface)
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(error == nil ? Color.clear : AppTheme.danger, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            if let error { Text(error).font(.caption).foregroundStyle(AppTheme.danger) }
        }
    }
}

/// Menu-style picker row for forms (city, category, plan…).
public struct PickerRow: View {
    public let label: String
    public let options: [String]
    @Binding public var selection: String
    public init(label: String, options: [String], selection: Binding<String>) {
        self.label = label; self.options = options; self._selection = selection
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold))
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) { selection = option }
                }
            } label: {
                HStack {
                    Text(selection.isEmpty ? "Select" : selection)
                        .foregroundStyle(selection.isEmpty ? .secondary : .primary)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding(12).background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("\(label): \(selection.isEmpty ? "not selected" : selection)")
        }
    }
}

/// Checkbox row for consent / terms agreement.
public struct CheckboxRow: View {
    @Environment(\.appTheme) private var theme
    public let title: String
    @Binding public var isChecked: Bool
    public init(title: String, isChecked: Binding<Bool>) {
        self.title = title; self._isChecked = isChecked
    }
    public var body: some View {
        Button { isChecked.toggle() } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                    .foregroundStyle(isChecked ? theme.primary : .secondary)
                    .font(.title3)
                Text(title).font(.subheadline).foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: AppTheme.minTapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(isChecked ? "Checked" : "Not checked")
        .accessibilityAddTraits(.isButton)
    }
}

/// Quantity stepper with min/max clamping (cart, guests, spots).
public struct QuantityStepper: View {
    @Binding public var value: Int
    public var range: ClosedRange<Int> = 1...10
    public var label: String = "Quantity"
    public init(value: Binding<Int>, range: ClosedRange<Int> = 1...10, label: String = "Quantity") {
        self._value = value; self.range = range; self.label = label
    }
    public var body: some View {
        HStack(spacing: 16) {
            stepperButton(systemImage: "minus", enabled: value > range.lowerBound) {
                value = max(range.lowerBound, value - 1)
            }
            Text("\(value)").font(.headline).frame(minWidth: 28)
            stepperButton(systemImage: "plus", enabled: value < range.upperBound) {
                value = min(range.upperBound, value + 1)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(range.upperBound, value + 1)
            case .decrement: value = max(range.lowerBound, value - 1)
            @unknown default: break
            }
        }
    }
    private func stepperButton(systemImage: String, enabled: Bool,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage).font(.headline)
                .frame(width: AppTheme.minTapTarget, height: AppTheme.minTapTarget)
                .background(AppTheme.surface).clipShape(Circle())
                .opacity(enabled ? 1 : 0.35)
        }
        .disabled(!enabled)
        .accessibilityLabel(systemImage == "plus" ? "Increase" : "Decrease")
    }
}

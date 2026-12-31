import SwiftUI

public extension View {
    /// Card container used across the library.
    func cardStyle() -> some View {
        padding().background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }
    /// Dismisses the keyboard when tapping outside a field (iOS).
    /// Simultaneous, so child buttons/toggles still receive their taps.
    /// Do not combine with `OTPField` on the same screen: its tap-to-focus
    /// and this dismiss would fight.
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(TapGesture().onEnded {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        })
    }
}

public extension Double {
    /// Formats a value as Indian Rupees, e.g. 1234.5 -> "₹1,234.50".
    var asINR: String {
        guard isFinite else { return "₹—" } // never render NaN/Infinity as money
        let f = NumberFormatter(); f.numberStyle = .currency; f.currencyCode = "INR"; f.locale = Locale(identifier: "en_IN")
        return f.string(from: NSNumber(value: self)) ?? "₹\(self)"
    }
}

public extension Int {
    /// `4215.asINR` — integer amounts format exactly like `Double` ones.
    var asINR: String { Double(self).asINR }
}

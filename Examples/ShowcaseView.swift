import SwiftUI
import SwiftUIComponents

/// Drop this view into a sample app target to preview every component.
/// It is an example, not part of the library product.
struct ShowcaseView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var query = ""
    @State private var notifications = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ProfileCard(name: "Arun Patil", subtitle: "Software Developer", initials: "AP")
                    HStack { StatCard(title: "Balance", value: "₹24,500", delta: "12% this month")
                             StatCard(title: "Spend", value: "₹8,200", delta: "4% this month", isPositive: false) }
                    InfoCard(title: "Tip", message: "Components respect Dynamic Type and VoiceOver labels.")
                    BarChartView(points: [.init(label: "Mon", value: 40), .init(label: "Tue", value: 65),
                                          .init(label: "Wed", value: 30), .init(label: "Thu", value: 80)])
                    LineChartView(values: [10, 25, 18, 40, 32, 55])
                    DonutChartView(segments: [.init(label: "Food", value: 45), .init(label: "Travel", value: 30),
                                              .init(label: "Bills", value: 25)])
                    SearchBar(text: $query)
                    LabeledTextField(label: "Email", placeholder: "you@example.com", text: $email,
                                     error: email.isEmpty || email.contains("@") ? nil : "Enter a valid email",
                                     keyboardType: .emailAddress)
                    LabeledSecureField(label: "Password", text: $password)
                    ToggleRow(title: "Notifications", subtitle: "Weekly summary", isOn: $notifications)
                    SkeletonCard()
                    PrimaryButton(title: "Continue", systemImage: "arrow.right") {}
                    SecondaryButton(title: "Cancel") {}
                }.padding()
            }.navigationTitle("Components")
        }
    }
}

// PreviewProvider (not the #Preview macro) so the example also builds
// with an iOS 16 deployment target.
struct ShowcaseView_Previews: PreviewProvider {
    static var previews: some View { ShowcaseView() }
}

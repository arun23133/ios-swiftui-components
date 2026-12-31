import SwiftUI
import SwiftUIComponents

/// A complete example app built only from library components.
/// Add the `Examples/` files to a sample app target in Xcode and set
/// `ExampleApp` as the entry point to run it. Not part of the library.
@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ExampleRootView()
                .appTheme(.standard)
        }
    }
}

struct ExampleRootView: View {
    var body: some View {
        TabView {
            DashboardScreen()
                .tabItem { Label("Home", systemImage: "house") }
            ChartsScreen()
                .tabItem { Label("Charts", systemImage: "chart.bar") }
            FormsScreen()
                .tabItem { Label("Forms", systemImage: "square.and.pencil") }
            SettingsScreen()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

struct DashboardScreen: View {
    @State private var toast: ToastItem?
    @State private var filter: String? = "all"
    private let filters = [ChipItem(id: "all", title: "All"),
                           ChipItem(id: "income", title: "Income"),
                           ChipItem(id: "expense", title: "Expense")]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    GradientCard(title: "Main Wallet balance", value: 24500.75.asINR,
                                 subtitle: "Example data")
                    ChipSelector(items: filters, selectedID: $filter)
                    StatGrid(items: [
                        StatItem(title: "Money in", value: 100000.asINR, delta: "12% this month"),
                        StatItem(title: "Money out", value: 11194.asINR, delta: "4% this month", isPositive: false),
                    ])
                    BannerView(message: "You are viewing example data. No real account is connected.",
                               style: .info)
                    ActionCard(title: "Weekly summary",
                               message: "See where your money went this week.",
                               actionTitle: "View analytics") {
                        toast = ToastItem(message: "Analytics would open here", style: .info)
                    }
                    PrimaryButton(title: "Send money", systemImage: "paperplane") {
                        toast = ToastItem(message: "Payment sent (example)")
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toast($toast)
        }
    }
}

struct ChartsScreen: View {
    private let week = [ChartPoint(label: "Mon", value: 1200), ChartPoint(label: "Tue", value: 800),
                        ChartPoint(label: "Wed", value: 2340), ChartPoint(label: "Thu", value: 450),
                        ChartPoint(label: "Fri", value: 1875), ChartPoint(label: "Sat", value: 3200),
                        ChartPoint(label: "Sun", value: 950)]
    private let categories = [ChartPoint(label: "Food", value: 4215),
                              ChartPoint(label: "Transfer", value: 5000),
                              ChartPoint(label: "Bills", value: 1479),
                              ChartPoint(label: "Travel", value: 500)]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Weekly spend").font(.headline)
                    BarChartView(points: week)
                    Text("Trend").font(.headline)
                    SparklineView(values: week.map(\.value))
                    LineChartView(values: week.map(\.value))
                    Text("By category").font(.headline)
                    HStack(alignment: .center, spacing: 20) {
                        DonutChartView(segments: categories)
                        ChartLegend(segments: categories)
                    }
                    HorizontalBarChart(points: categories)
                    HStack(spacing: 24) {
                        ProgressRing(progress: 0.72)
                        VStack(alignment: .leading) {
                            Text("Monthly goal").font(.headline)
                            Text("72% of the way there").foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Charts")
        }
    }
}

struct FormsScreen: View {
    @State private var email = ""
    @State private var password = ""
    @State private var amount = ""
    @State private var city = ""
    @State private var code = ""
    @State private var agreed = false
    @State private var guests = 2
    @State private var rating = 4
    @State private var step = 1
    @State private var toast: ToastItem?
    @State private var submitting = false

    private var emailError: String? {
        email.isEmpty || Validators.isValidEmail(email) ? nil : "Enter a valid email address"
    }
    private var canSubmit: Bool {
        Validators.isValidEmail(email) && Validators.passwordIssues(password).isEmpty
            && Validators.isValidAmount(amount, maximum: 24500.75) && agreed
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    StepIndicator(steps: ["Details", "Verify", "Done"], currentIndex: step)
                    LabeledTextField(label: "Email", placeholder: "you@example.com", text: $email,
                                     error: emailError, keyboardType: .emailAddress)
                    LabeledSecureField(label: "Password", text: $password)
                    if !password.isEmpty {
                        ForEach(Validators.passwordIssues(password), id: \.self) { issue in
                            Label(issue, systemImage: "exclamationmark.circle")
                                .font(.caption).foregroundStyle(AppTheme.warning)
                        }
                    }
                    AmountField(label: "Amount", text: $amount, maximum: 24500.75)
                    PickerRow(label: "City", options: ["Belagavi", "Bengaluru", "Mumbai", "Pune"],
                              selection: $city)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Verification code").font(.subheadline.weight(.semibold))
                        OTPField(code: $code)
                    }
                    HStack {
                        Text("Guests"); Spacer()
                        QuantityStepper(value: $guests, range: 1...8, label: "Guests")
                    }
                    HStack {
                        Text("Your rating"); Spacer()
                        RatingView(rating: $rating)
                    }
                    CheckboxRow(title: "I agree to the terms and understand this is an example form.",
                                isChecked: $agreed)
                    PrimaryButton(title: "Submit", isLoading: submitting, isEnabled: canSubmit) {
                        submitting = true
                        step = 2
                        toast = ToastItem(message: "Form submitted (example)")
                        submitting = false
                    }
                    if !canSubmit {
                        Text("Complete every field to enable submit.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Forms")
            .toast($toast)
        }
    }
}

struct SettingsScreen: View {
    @State private var notifications = true
    @State private var darkPreview = false
    @State private var query = ""
    @State private var showDeleteConfirm = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        AvatarView(name: "Arun Patil", size: 52)
                        VStack(alignment: .leading) {
                            Text("Arun Patil").font(.headline)
                            Text("Example profile").foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Preferences") {
                    ToggleRow(title: "Notifications", subtitle: "Weekly summary",
                              isOn: $notifications)
                    ToggleRow(title: "Dark preview", subtitle: "Preview only",
                              isOn: $darkPreview)
                }
                Section("Account") {
                    ListRow(item: ListRowItem(title: "Notifications", systemImage: "bell",
                                              badgeCount: 3)) {}
                    ListRow(item: ListRowItem(title: "Security", subtitle: "PIN and biometrics",
                                              systemImage: "lock")) {}
                    ListRow(item: ListRowItem(title: "Help", systemImage: "questionmark.circle")) {}
                }
                Section {
                    SearchBar(text: $query, placeholder: "Search settings")
                    if query.isEmpty {
                        EmptyStateView(title: "Nothing here yet",
                                       message: "Search results will appear here.",
                                       systemImage: "magnifyingglass")
                    }
                }
                Section {
                    DestructiveButton(title: "Delete account", systemImage: "trash") {
                        showDeleteConfirm = true
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Delete account?", isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) {}
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This is an example. Nothing will be deleted.")
            }
        }
    }
}

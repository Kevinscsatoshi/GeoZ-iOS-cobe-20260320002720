import SwiftUI

struct SettingsView: View {
    @Bindable var authViewModel: AuthViewModel
    @Bindable var themeManager: ThemeManager
    @State private var displayName = ""
    @State private var avatarURL = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(authViewModel.isAuthenticated ? "My Account" : "Sign In") {
                    if authViewModel.isAuthenticated {
                        TextField("Display Name", text: $displayName)
                        TextField("Avatar URL", text: $avatarURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                        LabeledContent("Email", value: authViewModel.user?.email ?? "Not signed in")
                    } else {
                        Text("Sign in to sync watchlists, theme preferences, and linked wallets across GeoZ.")
                            .foregroundStyle(.secondary)

                        Button("Continue with Google") {
                            Task { await authViewModel.signInWithGoogle() }
                        }

                        NavigationLink {
                            WalletConnectView(authViewModel: authViewModel)
                        } label: {
                            Label("Connect Wallet", systemImage: "wallet.pass.fill")
                        }
                    }
                }

                Section("Appearance") {
                    Toggle("Follow System", isOn: followsSystemBinding)

                    Picker("Theme", selection: themeBinding) {
                        ForEach(ThemeMode.allCases, id: \.self) { mode in
                            Text(mode == .day ? "Day" : "Night")
                                .tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(themeManager.followsSystem)
                }

                Section("Connected") {
                    if authViewModel.user != nil {
                        Label("Google is linked", systemImage: "checkmark.circle")
                    } else {
                        Button("Link Google Account") {
                            Task { await authViewModel.signInWithGoogle() }
                        }
                    }

                    if authViewModel.wallets.isEmpty {
                        Text("No wallets linked")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(authViewModel.wallets) { wallet in
                            HStack {
                                Text(walletLabel(wallet.address))
                                Spacer()
                                Button("Unlink") {
                                    Task { await authViewModel.unlinkWallet(walletId: wallet.id) }
                                }
                            }
                        }
                    }

                    NavigationLink {
                        WalletConnectView(authViewModel: authViewModel)
                    } label: {
                        Label("Add Wallet", systemImage: "plus.circle")
                    }
                }

                Section("Guide") {
                    GuideTipRow(
                        title: "Build",
                        detail: "Search a company, commodity, or ticker to create a working GeoZ chain.",
                        systemImage: "magnifyingglass"
                    )
                    GuideTipRow(
                        title: "Globe",
                        detail: "Use the globe for geographic context and hotspot exploration.",
                        systemImage: "globe.americas.fill"
                    )
                    GuideTipRow(
                        title: "Live",
                        detail: "Monitor Live Pulse, OSINT coverage, and Telegram in one intelligence workspace.",
                        systemImage: "dot.radiowaves.left.and.right"
                    )
                    GuideTipRow(
                        title: "Chain",
                        detail: "Inspect the focused supply-chain graph once a build is active.",
                        systemImage: "point.3.connected.trianglepath.dotted"
                    )
                    GuideTipRow(
                        title: "Telegram",
                        detail: "Telegram monitoring now lives inside Live so intelligence sources stay together.",
                        systemImage: "paperplane.fill"
                    )
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("My Account")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", action: saveProfile)
                        .disabled(hasProfileChanges == false || authViewModel.user == nil)
                }
            }
            .onAppear(perform: syncFormFromProfile)
            .onChange(of: authViewModel.user) { _, _ in
                syncFormFromProfile()
            }
        }
    }

    private var followsSystemBinding: Binding<Bool> {
        Binding(
            get: { themeManager.followsSystem },
            set: {
                themeManager.followsSystem = $0
            }
        )
    }

    private var themeBinding: Binding<ThemeMode> {
        Binding(
            get: { themeManager.mode },
            set: {
                themeManager.followsSystem = false
                themeManager.mode = $0
            }
        )
    }

    private var hasProfileChanges: Bool {
        normalized(displayName) != normalized(authViewModel.user?.displayName)
            || normalized(avatarURL) != normalized(authViewModel.user?.avatarURL)
    }

    private func syncFormFromProfile() {
        displayName = authViewModel.user?.displayName ?? ""
        avatarURL = authViewModel.user?.avatarURL ?? ""
    }

    private func saveProfile() {
        guard let user = authViewModel.user else { return }
        authViewModel.user = UserProfile(
            id: user.id,
            email: user.email,
            displayName: normalized(displayName),
            avatarURL: normalized(avatarURL)
        )
    }

    private func walletLabel(_ address: String) -> String {
        let prefix = String(address.prefix(8))
        let suffix = String(address.suffix(4))
        return "\(prefix)...\(suffix)"
    }

    private func normalized(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), trimmed.isEmpty == false else {
            return nil
        }
        return trimmed
    }
}

private struct GuideTipRow: View {
    let title: String
    let detail: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .foregroundStyle(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

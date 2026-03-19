import SwiftUI

struct AuthView: View {
    @Bindable var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text("Sign in to sync watchlists, settings and linked wallets.")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                GlassButton(action: {
                    Task { await authViewModel.signInWithGoogle() }
                }) {
                    Label("Sign in with Google", systemImage: "g.circle.fill")
                        .frame(maxWidth: .infinity)
                }

                NavigationLink {
                    WalletConnectView(authViewModel: authViewModel)
                } label: {
                    Label("Connect Wallet", systemImage: "wallet.pass.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .liquidGlassCard()
                }
                .buttonStyle(.plain)

                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(24)
            .navigationTitle("Account")
        }
    }
}

import SwiftUI

struct WalletConnectView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var address = ""
    @State private var signature = ""
    @State private var message = ""

    var body: some View {
        Form {
            Section("Wallet SIWE") {
                TextField("Wallet Address", text: $address)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Signed Message", text: $message, axis: .vertical)
                    .lineLimit(3...5)
                TextField("Signature", text: $signature, axis: .vertical)
                    .lineLimit(2...4)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Verify and Sign In") {
                    Task {
                        await authViewModel.signInWithWallet(address: address, signature: signature, message: message)
                    }
                }
            }

            Section {
                Text("WalletConnect / Reown AppKit integration is scaffolded at the service layer. The UI currently exposes a raw SIWE bridge so the app remains compilable before mobile project IDs are configured.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Connect Wallet")
    }
}

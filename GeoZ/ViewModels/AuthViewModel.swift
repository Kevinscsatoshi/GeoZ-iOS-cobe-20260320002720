import Observation

@MainActor
@Observable
final class AuthViewModel {
    var user: UserProfile?
    var wallets: [Wallet] = []
    var isLoading = false
    var errorMessage: String?

    private let authService: AuthService

    init(authService: AuthService = AuthService()) {
        self.authService = authService
    }

    var isAuthenticated: Bool {
        user != nil
    }

    func signInWithGoogle() async {
        isLoading = true
        defer { isLoading = false }

        do {
            user = try await authService.signInWithGoogle()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signInWithWallet(address: String, signature: String, message: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            user = try await authService.signInWithWallet(address: address, signature: signature, message: message)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func unlinkWallet(walletId: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.unlinkWallet(walletId: walletId)
            wallets.removeAll { $0.id == walletId }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

import AuthenticationServices
import Foundation

enum AuthServiceError: LocalizedError {
    case googleAuthUnavailable
    case cancelled
    case invalidRedirect

    var errorDescription: String? {
        switch self {
        case .googleAuthUnavailable:
            "Google OAuth is not configured for the iOS client yet."
        case .cancelled:
            "Authentication was cancelled."
        case .invalidRedirect:
            "The OAuth callback could not be validated."
        }
    }
}

@MainActor
final class AuthSessionCoordinator: NSObject, ASWebAuthenticationPresentationContextProviding {
    private var session: ASWebAuthenticationSession?
    private var continuation: CheckedContinuation<URL, Error>?

    func start(url: URL, callbackScheme: String) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackScheme) { url, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let url else {
                    continuation.resume(throwing: AuthServiceError.invalidRedirect)
                    return
                }
                continuation.resume(returning: url)
            }

            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = true
            self.session = session
            session.start()
        }
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow) ?? ASPresentationAnchor()
    }
}

struct AuthService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func signInWithGoogle() async throws -> UserProfile {
        throw AuthServiceError.googleAuthUnavailable
    }

    func signInWithWallet(address: String, signature: String, message: String) async throws -> UserProfile {
        var request = URLRequest(url: APIConfig.walletVerify)
        request.httpMethod = "POST"
        let response: WalletAuthResponse = try await apiClient.send(
            request,
            body: ["message": message, "signature": signature]
        )
        return UserProfile(
            id: response.user?.id ?? UUID().uuidString,
            email: response.user?.email,
            displayName: address,
            avatarURL: nil
        )
    }

    func requestWalletNonce(address: String, chainId: Int?) async throws -> WalletNonceResponse {
        try await apiClient.fetch(APIConfig.walletNonce(address: address, chainId: chainId))
    }

    func linkWallet(address: String, signature: String, message: String) async throws {
        var request = URLRequest(url: APIConfig.walletLink)
        request.httpMethod = "POST"
        let _: WalletAuthResponse = try await apiClient.send(
            request,
            body: ["message": message, "signature": signature]
        )
    }

    func unlinkWallet(walletId: String) async throws {
        var request = URLRequest(url: APIConfig.walletLink)
        request.httpMethod = "DELETE"
        let _: WalletLinkDeleteResponse = try await apiClient.send(
            request,
            body: ["walletId": walletId]
        )
    }
}

private struct WalletLinkDeleteResponse: Decodable {
    let ok: Bool
}

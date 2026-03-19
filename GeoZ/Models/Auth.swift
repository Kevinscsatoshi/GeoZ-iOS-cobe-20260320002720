import Foundation

struct UserProfile: Codable, Sendable, Identifiable, Hashable {
    let id: String
    let email: String?
    let displayName: String?
    let avatarURL: String?
}

struct Wallet: Codable, Sendable, Identifiable, Hashable {
    let id: String
    let address: String
    let chainId: Int?
    let createdAt: String?
}

struct WalletNonceResponse: Codable, Sendable {
    let nonce: String
    let expiresInSeconds: Int
}

struct WalletAuthResponse: Codable, Sendable {
    struct AuthenticatedWallet: Codable, Sendable, Hashable {
        let address: String
        let chainId: Int?
    }

    struct AuthenticatedUser: Codable, Sendable, Hashable {
        let id: String
        let email: String?
    }

    let ok: Bool
    let user: AuthenticatedUser?
    let wallet: AuthenticatedWallet?
}

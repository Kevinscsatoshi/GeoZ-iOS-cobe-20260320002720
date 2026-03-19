import Foundation

enum APIClientError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case emptyPayload

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "Invalid server response."
        case let .httpError(statusCode, message):
            message ?? "Request failed with status \(statusCode)."
        case .emptyPayload:
            "The server returned an empty payload."
        }
    }
}

actor APIClient {
    static let shared = APIClient()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(session: URLSession = .shared) {
        self.session = session
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        self.decoder = decoder
        self.encoder = JSONEncoder()
    }

    func fetch<T: Decodable>(_ url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.timeoutInterval = 25
        return try await fetch(request)
    }

    func fetch<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data = try await requestData(request)
        guard !data.isEmpty else { throw APIClientError.emptyPayload }
        return try decoder.decode(T.self, from: data)
    }

    func send<Body: Encodable, T: Decodable>(
        _ request: URLRequest,
        body: Body,
        responseType: T.Type = T.self
    ) async throws -> T {
        var request = request
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        return try await fetch(request)
    }

    func requestData(_ request: URLRequest, retryCount: Int = 1) async throws -> Data {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIClientError.invalidResponse
            }

            guard (200..<300).contains(httpResponse.statusCode) else {
                let serverMessage = try? decoder.decode(ServerErrorEnvelope.self, from: data).error
                throw APIClientError.httpError(statusCode: httpResponse.statusCode, message: serverMessage)
            }

            return data
        } catch {
            guard retryCount > 0 else { throw error }
            return try await requestData(request, retryCount: retryCount - 1)
        }
    }
}

private struct ServerErrorEnvelope: Decodable {
    let error: String
}

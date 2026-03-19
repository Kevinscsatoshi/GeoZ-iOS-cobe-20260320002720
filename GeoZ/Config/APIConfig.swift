import Foundation

enum APIConfig {
    static let baseURLString = "https://geo-z.vercel.app"
    static let baseURL = URL(string: baseURLString)!

    static func searchSuggest(query: String) -> URL {
        endpoint(path: "/api/search/suggest", queryItems: [
            URLQueryItem(name: "q", value: query)
        ])
    }

    static func graph(query: String, perf: Bool = false) -> URL {
        endpoint(path: "/api/graph", queryItems: [
            URLQueryItem(name: "q", value: query),
            perf ? URLQueryItem(name: "perf", value: "1") : nil
        ].compactMap { $0 })
    }

    static func graphEvents(query: String) -> URL {
        endpoint(path: "/api/graph/events", queryItems: [
            URLQueryItem(name: "q", value: query)
        ])
    }

    static func traceInsight(query: String, fromId: String, toId: String) -> URL {
        endpoint(path: "/api/graph/trace-insight", queryItems: [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "fromId", value: fromId),
            URLQueryItem(name: "toId", value: toId)
        ])
    }

    static func market(tickers: [String]) -> URL {
        endpoint(path: "/api/market", queryItems: [
            URLQueryItem(name: "tickers", value: tickers.joined(separator: ","))
        ])
    }

    static func eventsLive(limit: Int = 12, force: Bool = false) -> URL {
        endpoint(path: "/api/events/live", queryItems: [
            URLQueryItem(name: "limit", value: String(limit)),
            force ? URLQueryItem(name: "force", value: "1") : nil
        ].compactMap { $0 })
    }

    static func news(keywords: [String], limit: Int = 24, maxAgeHours: Int = 48) -> URL {
        endpoint(path: "/api/news", queryItems: [
            URLQueryItem(name: "keywords", value: keywords.joined(separator: ",")),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "maxAgeHours", value: String(maxAgeHours))
        ])
    }

    static func telegramNews(keywords: [String], limit: Int = 24) -> URL {
        endpoint(path: "/api/telegram-news", queryItems: [
            URLQueryItem(name: "keywords", value: keywords.joined(separator: ",")),
            URLQueryItem(name: "limit", value: String(limit))
        ])
    }

    static func walletNonce(address: String, chainId: Int? = nil) -> URL {
        endpoint(path: "/api/auth/wallet/nonce", queryItems: [
            URLQueryItem(name: "address", value: address),
            chainId.map { URLQueryItem(name: "chainId", value: String($0)) }
        ].compactMap { $0 })
    }

    static let walletVerify = baseURL.appending(path: "/api/auth/wallet/verify")
    static let walletLink = baseURL.appending(path: "/api/auth/wallet/link")

    private static func endpoint(path: String, queryItems: [URLQueryItem]) -> URL {
        var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)
        components?.queryItems = queryItems.isEmpty ? nil : queryItems
        guard let url = components?.url else {
            preconditionFailure("Failed to construct URL for \(path)")
        }
        return url
    }
}

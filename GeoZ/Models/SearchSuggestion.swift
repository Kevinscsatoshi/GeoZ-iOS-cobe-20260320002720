import Foundation

struct SearchSuggestion: Codable, Sendable, Identifiable, Hashable {
    let id: String
    let query: String
    let primaryText: String
    let secondaryText: String?
    let kind: SuggestionKind
    let ticker: String?
    let companyName: String?
    let instrumentType: String?
}

enum SuggestionKind: String, Codable, Sendable {
    case company
    case commodity
}

struct SearchSuggestionsResponse: Codable, Sendable {
    let suggestions: [SearchSuggestion]
}

struct ResolvedQuery: Codable, Sendable, Hashable {
    let kind: SuggestionKind
    let displayName: String
    let ticker: String?
    let instrumentType: String?
    let queryInput: String
}

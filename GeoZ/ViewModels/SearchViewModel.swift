import Observation

@MainActor
@Observable
final class SearchViewModel {
    var query = ""
    var suggestions: [SearchSuggestion] = []
    var isLoading = false
    var isSuggestionOpen = false
    var errorMessage: String?

    private let service: SearchService
    private let debouncer = Debouncer(delayMilliseconds: Constants.searchDebounceMS)

    init(service: SearchService = SearchService()) {
        self.service = service
    }

    func updateQuery(_ value: String) {
        query = value
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            suggestions = []
            isSuggestionOpen = false
            errorMessage = nil
            Task { await debouncer.cancel() }
            return
        }

        Task {
            await debouncer.schedule { [weak self] in
                guard let self else { return }
                await self.loadSuggestions(for: trimmed)
            }
        }
    }

    func closeSuggestions() {
        isSuggestionOpen = false
    }

    private func loadSuggestions(for query: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let suggestions = try await service.suggest(query: query)
            self.suggestions = Array(suggestions.prefix(Constants.searchMaxSuggestions))
            self.isSuggestionOpen = !suggestions.isEmpty
        } catch {
            suggestions = []
            errorMessage = error.localizedDescription
            isSuggestionOpen = true
        }

        isLoading = false
    }
}

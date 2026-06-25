import Combine
import Foundation

enum PokemonSearchEmptyState: Equatable {
    case initial
    case loading
    case noResults(String)
    case failed(String)
}

@MainActor
final class PokemonSearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var pokemonList: [PokemonSpecies] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var totalCount = 0
    @Published private(set) var hasSearched = false

    private let pageSize = 20
    private var offset = 0
    private var activeSearchTerm = ""
    private var cancellable: AnyCancellable?
    private var searchTextCancellable: AnyCancellable?
    private let service: PokemonAPIService

    init(service: PokemonAPIService = PokemonAPIService()) {
        self.service = service
        observeSearchText()
    }

    var trimmedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSearch: Bool {
        !trimmedSearchText.isEmpty && !isLoading
    }

    var canLoadMore: Bool {
        hasSearched &&
        !isLoading &&
        pokemonList.count < totalCount
    }

    var emptyState: PokemonSearchEmptyState {
        if isLoading {
            return .loading
        }

        if let errorMessage {
            return .failed(errorMessage)
        }

        if hasSearched {
            return .noResults(trimmedSearchText)
        }

        return .initial
    }

    func search() {
        guard canSearch else { return }

        cancellable?.cancel()
        activeSearchTerm = trimmedSearchText
        offset = 0
        pokemonList = []
        totalCount = 0
        hasSearched = true

        requestPage(replacingResults: true)
    }

    func loadMoreIfNeeded(currentItem: PokemonSpecies) {
        guard currentItem.id == pokemonList.last?.id, canLoadMore else {
            return
        }
        requestPage(replacingResults: false)
    }

    func retry() {
        guard !activeSearchTerm.isEmpty else {
            search()
            return
        }

        requestPage(replacingResults: pokemonList.isEmpty)
    }

    private func observeSearchText() {
        searchTextCancellable = $searchText
            .dropFirst()
            .map {
                $0.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter(\.isEmpty)
            .sink { [weak self] _ in
                self?.resetSearch()
            }
    }

    private func resetSearch() {
        cancellable?.cancel()
        cancellable = nil
        activeSearchTerm = ""
        offset = 0
        pokemonList = []
        totalCount = 0
        errorMessage = nil
        isLoading = false
        hasSearched = false
    }

    private func requestPage(replacingResults: Bool) {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        cancellable = service.search(
            name: activeSearchTerm,
            limit: pageSize,
            offset: offset
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { [weak self] completion in
                guard let self else { return }
                self.isLoading = false

                if case .failure(let error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            },
            receiveValue: { [weak self] result in
                guard let self else { return }

                if replacingResults {
                    self.pokemonList = result.items
                } else {
                    let existingIDs = Set(self.pokemonList.map(\.id))
                    self.pokemonList.append(contentsOf: result.items.filter {
                        !existingIDs.contains($0.id)
                    })
                }

                self.offset = self.pokemonList.count
                self.totalCount = result.totalCount
            }
        )
    }
}

import SwiftUI

@MainActor
struct PokemonSearchView: View {
    @StateObject private var viewModel: PokemonSearchViewModel
    @FocusState private var isSearchFieldFocused: Bool

    init() {
        _viewModel = StateObject(wrappedValue: PokemonSearchViewModel())
    }

    init(viewModel: PokemonSearchViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchControls
                resultContent
            }
            .navigationTitle("Pokémon Search")
            .navigationDestination(for: PokemonSpecies.self) { pokemon in
                PokemonDetailView(pokemon: pokemon)
            }
        }
    }

    private var searchControls: some View {
        HStack(spacing: 10) {
            TextField("Enter Pokémon name", text: $viewModel.searchText)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isSearchFieldFocused)
                .onSubmit(search)

            Button("Search", action: search)
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSearch)
        }
        .padding()
        .background(.bar)
    }

    @ViewBuilder
    private var resultContent: some View {
        if viewModel.pokemonList.isEmpty {
            emptyState
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture {
                    isSearchFieldFocused = false
                }
        } else {
            resultList
        }
    }

    private var resultList: some View {
        List {
            ForEach(viewModel.pokemonList) { pokemon in
                NavigationLink(value: pokemon) {
                    PokemonRowView(pokemon: pokemon)
                }
                .listRowBackground(Color.pokemonColor(pokemon.color?.name))
                .onAppear {
                    viewModel.loadMoreIfNeeded(currentItem: pokemon)
                }
            }

            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView("Loading more…")
                    Spacer()
                }
            }

            if let errorMessage = viewModel.errorMessage {
                InlineErrorView(message: errorMessage, retry: viewModel.retry)
            }
        }
        .listStyle(.insetGrouped)
        .scrollDismissesKeyboard(.interactively)
    }

    private func search() {
        isSearchFieldFocused = false
        viewModel.search()
    }

    @ViewBuilder
    private var emptyState: some View {
        switch viewModel.emptyState {
        case .initial:
            ContentUnavailableView(
                "Find a Pokémon",
                systemImage: "magnifyingglass",
                description: Text("Enter part of a Pokémon name, then tap Search.")
            )
            .accessibilityIdentifier("search.initialState")

        case .loading:
            ContentUnavailableView {
                Label("Searching Pokémon", systemImage: "sparkles")
            } description: {
                ProgressView()
                    .padding(.top, 8)
            }

        case .noResults(let searchText):
            ContentUnavailableView.search(text: searchText)

        case .failed(let message):
            ContentUnavailableView {
                Label("Search Failed", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again", action: viewModel.retry)
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("error.retry")
            }
        }
    }
}

private struct PokemonRowView: View {
    let pokemon: PokemonSpecies

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(pokemon.name.displayName)
                .font(.headline)

            Text("Capture rate: \(pokemon.captureRate)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("pokemon.row.\(pokemon.id)")
    }
}

private struct InlineErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Try Again", action: retry)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PokemonSearchView()
}

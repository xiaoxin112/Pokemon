import SwiftUI

@main
struct PokemonApp: App {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    var body: some Scene {
        WindowGroup {
            if hasSeenWelcome {
                PokemonSearchView()
            } else {
                VStack(spacing: 24) {
                    Text("Welcome to Pokémon Search")
                    Button("Start") {
                        hasSeenWelcome = true
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.purple.opacity(0.3))
            }
        }
    }
}

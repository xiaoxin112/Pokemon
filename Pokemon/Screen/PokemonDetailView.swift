import SwiftUI

struct PokemonDetailView: View {
    let pokemon: PokemonSpecies

    var body: some View {
        List {
            Section("Pokémon") {
                LabeledContent("Name", value: pokemon.name.displayName)
                LabeledContent("Capture rate", value: "\(pokemon.captureRate)")
            }

            Section("Abilities") {
                if pokemon.abilities.isEmpty {
                    Text("No abilities available")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(pokemon.abilities, id: \.self) { ability in
                        Label(ability.displayName, systemImage: "bolt.fill")
                    }
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

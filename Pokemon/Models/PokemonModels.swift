import Foundation

struct PokemonSpecies: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let captureRate: Int
    let color: PokemonColorInfo?
    let pokemons: [PokemonInfo]

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case captureRate = "capture_rate"
        case color = "pokemon_v2_pokemoncolor"
        case pokemons = "pokemon_v2_pokemons"
    }

    var abilities: [String] {
        pokemons.first?.abilities.compactMap(\.ability?.name) ?? []
    }
}

struct PokemonColorInfo: Codable, Hashable {
    let name: String
}

struct PokemonInfo: Codable, Hashable {
    let id: Int
    let name: String
    let abilities: [PokemonAbilityInfo]

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case abilities = "pokemon_v2_pokemonabilities"
    }
}

struct PokemonAbilityInfo: Codable, Hashable {
    let ability: AbilityInfo?

    enum CodingKeys: String, CodingKey {
        case ability = "pokemon_v2_ability"
    }
}

struct AbilityInfo: Codable, Hashable {
    let name: String
}

struct PokemonSearchResult {
    let items: [PokemonSpecies]
    let totalCount: Int
}

struct GraphQLResponse<Payload: Decodable>: Decodable {
    let data: Payload?
    let errors: [GraphQLError]?
}

struct GraphQLError: Decodable {
    let message: String
}

struct PokemonSearchPayload: Decodable {
    let species: [PokemonSpecies]
    let aggregateContainer: PokemonSpeciesAggregateContainer

    enum CodingKeys: String, CodingKey {
        case species = "pokemon_v2_pokemonspecies"
        case aggregateContainer = "pokemon_v2_pokemonspecies_aggregate"
    }
}

struct PokemonSpeciesAggregateContainer: Decodable {
    let aggregate: PokemonSpeciesAggregate?
}

struct PokemonSpeciesAggregate: Decodable {
    let count: Int
}

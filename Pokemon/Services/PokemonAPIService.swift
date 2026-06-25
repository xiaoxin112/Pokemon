import Combine
import Foundation

enum PokemonAPIError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case graphQL(String)
    case missingData

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpStatus(let statusCode):
            return "The server returned HTTP \(statusCode)."
        case .graphQL(let message):
            return message
        case .missingData:
            return "The response did not contain Pokémon data."
        }
    }
}

final class PokemonAPIService {
    private let endpoint = URL(string: "https://beta.pokeapi.co/graphql/v1beta")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func search(
        name: String,
        limit: Int,
        offset: Int
    ) -> AnyPublisher<PokemonSearchResult, Error> {
        do {
            let request = try makeSearchRequest(name: name, limit: limit, offset: offset)

            return session.dataTaskPublisher(for: request)
                .tryMap { output in
                    guard let response = output.response as? HTTPURLResponse else {
                        throw PokemonAPIError.invalidResponse
                    }

                    guard 200..<300 ~= response.statusCode else {
                        throw PokemonAPIError.httpStatus(response.statusCode)
                    }

                    return output.data
                }
                .decode(type: GraphQLResponse<PokemonSearchPayload>.self, decoder: JSONDecoder())
                .tryMap { response in
                    if let message = response.errors?.first?.message {
                        throw PokemonAPIError.graphQL(message)
                    }

                    guard let payload = response.data else {
                        throw PokemonAPIError.missingData
                    }

                    return PokemonSearchResult(
                        items: payload.species,
                        totalCount: payload.aggregateContainer.aggregate?.count ?? payload.species.count
                    )
                }
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
    }

    private func makeSearchRequest(
        name: String,
        limit: Int,
        offset: Int
    ) throws -> URLRequest {
        let query = """
        query SearchPokemon($name: String!, $limit: Int!, $offset: Int!) {
          pokemon_v2_pokemonspecies(
            where: {name: {_ilike: $name}}
            order_by: {id: asc}
            limit: $limit
            offset: $offset
          ) {
            id
            name
            capture_rate
            pokemon_v2_pokemoncolor {
              name
            }
            pokemon_v2_pokemons(limit: 1) {
              id
              name
              pokemon_v2_pokemonabilities {
                pokemon_v2_ability {
                  name
                }
              }
            }
          }
          pokemon_v2_pokemonspecies_aggregate(
            where: {name: {_ilike: $name}}
          ) {
            aggregate {
              count
            }
          }
        }
        """

        let body: [String: Any] = [
            "query": query,
            "variables": [
                "name": "%\(name)%",
                "limit": limit,
                "offset": offset
            ]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }
}

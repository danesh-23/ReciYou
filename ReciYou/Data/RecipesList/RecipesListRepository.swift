//
//  RecipeRepository.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import Foundation

/// Protocol defining recipe data access operations
/// This abstraction allows easy swapping between JSON, API, or other data sources
protocol RecipesListRepository: Sendable {
    /// Fetch all recipes from the data source
    /// - Throws: RepositoryError if the operation fails
    func fetchRecipes() async throws -> [Recipe]

    /// Search recipes with specific criteria
    /// - Parameter criteria: The search and filter criteria to apply
    /// - Throws: RepositoryError if the operation fails
    func searchRecipes(criteria: SearchCriteria) async throws -> [Recipe]
}

/// Errors that can occur during repository operations
enum RepositoryError: LocalizedError {
    case fileNotFound(String)
    case decodingFailed(Error)
    case invalidData
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let filename):
            return "Could not find data file: \(filename)"
        case .decodingFailed(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .invalidData:
            return "The data format is invalid"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

extension RecipesListRepository {
    func searchRecipes(criteria: SearchCriteria) async throws -> [Recipe] {
        let allRecipes = try await fetchRecipes()

        // If no criteria are set, return all recipes
        guard !criteria.isEmpty else {
            return allRecipes
        }

        return allRecipes.filter { criteria.matches($0) }
    }
}

/// JSON-based implementation of RecipeRepository
/// Reads recipes from a bundled JSON file
final class JSONRecipesListRepository: RecipesListRepository {
    private let filename: String
    private let bundle: Bundle

    init(filename: String = "recipes", bundle: Bundle = .main) {
        self.filename = filename
        self.bundle = bundle
    }

    func fetchRecipes() async throws -> [Recipe] {
        // Locate the JSON file in the bundle
        guard let url = bundle.url(forResource: filename, withExtension: "json") else {
            throw RepositoryError.fileNotFound("\(filename).json")
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let recipes = try decoder.decode([Recipe].self, from: data)

            return recipes
        } catch let error as DecodingError {
            throw RepositoryError.decodingFailed(error)
        } catch {
            throw RepositoryError.invalidData
        }
    }
}

/// API-based  implementation of RecipeRepository
/// Would hit endpoint defined in Data
final class RemoteRecipesListRepository<Remote: API>: RecipesListRepository where Remote.Endpoint == RecipesListEndpoint {
    private let remote: Remote

    init(remote: Remote = APIImpl<RecipesListEndpoint>()) {
        self.remote = remote
    }

    func fetchRecipes() async throws -> [Recipe] {
        do {
            let endpoint = RecipesListEndpoint.recipesList
            let apiResponse: [Recipe] = try await remote.request(endpoint)

            // any processing / filtering that needs to happen to ensure valid recipe goes here and is returned

            return apiResponse
        } catch {
            throw error
        }
    }

    // Separate implementation as this would presumably hit different endpoints
    func searchRecipes(criteria: SearchCriteria) async throws -> [Recipe] {
        return []
    }
}

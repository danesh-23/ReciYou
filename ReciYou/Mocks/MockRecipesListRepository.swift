//
//  MockRecipesListRepository.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

/// Mock repository for testing ViewModel behavior
@MainActor
final class MockRecipesListRepository: RecipesListRepository {
    var recipesToReturn: [Recipe]
    var shouldThrowError: Bool
    var errorToThrow: Error

    // Tracking for verification
    var fetchRecipesCalled: Bool
    var searchRecipesCalled: Bool
    var lastSearchCriteria: SearchCriteria?

    init(recipesToReturn: [Recipe] = [], shouldThrowError: Bool = false, errorToThrow: Error = RepositoryError.invalidData, fetchRecipesCalled: Bool = false, searchRecipesCalled: Bool = false, lastSearchCriteria: SearchCriteria? = nil) {
        self.recipesToReturn = recipesToReturn
        self.shouldThrowError = shouldThrowError
        self.errorToThrow = errorToThrow
        self.fetchRecipesCalled = fetchRecipesCalled
        self.searchRecipesCalled = searchRecipesCalled
        self.lastSearchCriteria = lastSearchCriteria
    }

    func fetchRecipes() async throws -> [Recipe] {
        fetchRecipesCalled = true

        if shouldThrowError {
            throw errorToThrow
        }

        return recipesToReturn
    }

    func searchRecipes(criteria: SearchCriteria) async throws -> [Recipe] {
        searchRecipesCalled = true
        lastSearchCriteria = criteria

        if shouldThrowError {
            throw errorToThrow
        }

        // Simple mock filtering - just check if query matches title
        if criteria.isEmpty {
            return recipesToReturn
        }

        return recipesToReturn.filter { recipe in
            if !criteria.query.isEmpty {
                return recipe.title.contains(criteria.query)
            }
            return true
        }
    }
}

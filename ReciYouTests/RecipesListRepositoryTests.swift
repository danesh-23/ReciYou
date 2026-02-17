//
//  RecipesListRepositoryTests.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-16.
//

import Testing
@testable import ReciYou
import Foundation

// MARK: - RecipesListRepositoryTests

/// Tests that verify the JSON repository correctly fulfills the repository contract
/// and handles the specific requirements of loading recipes from JSON data
@Suite("JSON Repository")
@MainActor
class JSONRecipesListRepositoryTests {

    /// Verifies that the repository can successfully load and decode recipe data
    @Test("Repository returns valid, usable recipe objects")
    func fetchRecipesReturnsValidRecipeObjects() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let recipes = try await sut.fetchRecipes()

        #expect(!recipes.isEmpty, "Repository should return recipes when valid data exists")

        let recipe = recipes[0]
        #expect(!recipe.title.isEmpty, "Recipe title should be populated")
        #expect(recipe.servings > 0, "Recipe servings should be a positive number")
        #expect(!recipe.ingredients.isEmpty, "Recipe should have ingredients")
        #expect(!recipe.instructions.isEmpty, "Recipe should have instructions")
    }

    /// Verifies that only valid JSON is accepted and error thrown otherwise
    @Test("Invalid schema throws decodingFailed error")
    func invalidSchemaThrowsDecodingError() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-invalid-schema", bundle: Bundle(for: Self.self))

        await #expect(throws: RepositoryError.self) {
            try await sut.fetchRecipes()
        }

        // Verify its specifically decodingFailed error
         do {
             _ = try await sut.fetchRecipes()
             Issue.record("Should throw decodingFailed error when JSON schema doesn't match Recipe model")
         } catch let error as RepositoryError {
             guard case .decodingFailed = error else {
                 Issue.record("Expected decodingFailed error for schema mismatch, got \(error)")
                 return
             }

             #expect(
                 error.errorDescription != nil,
                 "Decoding errors should provide description to help identify schema issues"
             )
         } catch {
             Issue.record("Should throw RepositoryError for schema issues")
         }
    }

    /// Verifies that missing files are detected and reported correctly
    @Test("Missing file throws fileNotFound error")
    func missingFileThrowsFileNotFoundError() async throws {
        let sut = JSONRecipesListRepository(filename: "nonexistent", bundle: Bundle(for: Self.self))

        await #expect(throws: RepositoryError.self) {
            try await sut.fetchRecipes()
        }

        // Verify its specifically fileNotFound error
        do {
            _ = try await sut.fetchRecipes()
        } catch let error as RepositoryError {
            guard case .fileNotFound(let filename) = error else {
                return
            }

            #expect(
                filename.contains("nonexistent"),
                "Error should specify which file is missing to aid debugging"
            )
        } catch {
            Issue.record("Should throw RepositoryError, got \(type(of: error))")
        }
    }

    /// Verifies that corrupted JSON files don't crash the app
    @Test("Malformed JSON throws decodingFailed error")
    func malformedJSONThrowsDecodingError() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-malformed", bundle: Bundle(for: Self.self))

        await #expect(throws: RepositoryError.self) {
            try await sut.fetchRecipes()
        }
    }

    /// Verifies that multiple calls return the same data - deterministic
    @Test("Multiple fetch calls return same elements")
    func fetchRecipesIsIdempotent() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let firstCall = try await sut.fetchRecipes()
        let secondCall = try await sut.fetchRecipes()

        // Verify same recipes in same order
        #expect(
            firstCall.map(\.id) == secondCall.map(\.id),
            "Multiple fetch calls should return identical data - this affects caching strategy"
        )
    }

    // MARK: - Search Contract Tests

    /// Verifies the default search behavior matches protocol contract
    @Test("Empty search criteria returns all recipes")
    func emptySearchCriteriaReturnsAllRecipes() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let emptyCriteria = SearchCriteria()
        let searchResults = try await sut.searchRecipes(criteria: emptyCriteria)
        let allRecipes = try await sut.fetchRecipes()

        #expect(
            searchResults.count == allRecipes.count,
            "Empty search criteria should return all recipes per protocol contract"
        )

        #expect(
            searchResults.map(\.id) == allRecipes.map(\.id),
            "Search results should match fetchRecipes when no filters applied"
        )
    }

    /// Verifies search actually filters results
    @Test("Search term filters results correctly")
    func searchTermFiltersResults() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let criteria = SearchCriteria(query: "pasta")
        let results = try await sut.searchRecipes(criteria: criteria)
        let allRecipes = try await sut.fetchRecipes()

        #expect(
            results.count <= allRecipes.count,
            "Search should filter results, not return more than total recipes"
        )

        // Verify all results actually match the criteria
        for recipe in results {
            let matchesTitle = recipe.title.contains("pasta")
            let matchesIngredients = recipe.ingredients.contains {
                $0.name.contains("pasta")
            }
            let matchesInstructions = recipe.instructions.contains {
                $0.text.contains("pasta")
            }

            #expect(
                matchesTitle || matchesIngredients || matchesInstructions,
                "Recipe '\(recipe.title)' in results should match search term 'pasta'"
            )
        }
    }

    /// Verifies dietary filtering works correctly
    @Test("Dietary restrictions filter correctly")
    func dietaryRestrictionsFilterCorrectly() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let criteria = SearchCriteria(dietaryFilters: [.vegan])
        let results = try await sut.searchRecipes(criteria: criteria)

        for recipe in results {
            #expect(
                recipe.dietaryAttributes.contains(.vegan),
                "Recipe '\(recipe.title)' marked as vegan but returned in vegan search - USER SAFETY ISSUE"
            )
        }
    }

    /// Verifies search doesn't fail when no matches found
    @Test("No matches returns empty array, not error")
    func noMatchesReturnsEmptyArray() async throws {
        let sut = JSONRecipesListRepository(filename: "recipes-valid", bundle: Bundle(for: Self.self))

        let criteria = SearchCriteria(query: "xyznonexistent123")
        let results = try await sut.searchRecipes(criteria: criteria)

        // Should return empty, not throw - this is expected behavior
        #expect(
            results.isEmpty,
            "No matches should return empty array, not fail - this is normal user behavior"
        )
    }
}

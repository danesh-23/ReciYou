//
//  RecipeListViewModel.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import Foundation
import Observation

/// Represents the current state of the recipe list view
enum RecipeListState: Equatable {
    case idle
    case loading
    case loaded([Recipe])
    case error(String)

    var recipes: [Recipe] {
        if case .loaded(let recipes) = self {
            return recipes
        }
        return []
    }

    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }

    var errorMessage: String? {
        if case .error(let message) = self {
            return message
        }
        return nil
    }
}

@MainActor
@Observable
final class RecipeListViewModel {

    // MARK: - Published State
    private(set) var state: RecipeListState = .idle
    var searchCriteria = SearchCriteria()

    // MARK: - Computed Properties
    var recipes: [Recipe] {
        state.recipes
    }

    var isLoading: Bool {
        state.isLoading
    }

    var hasActiveFilters: Bool {
        !searchCriteria.isEmpty
    }

    var activeFilterCount: Int {
        var count = 0
        if !searchCriteria.query.isEmpty { count += 1 }
        if searchCriteria.isVegetarianOnly { count += 1 }
        if searchCriteria.servingsRange != nil { count += 1 }
        if !searchCriteria.includedIngredients.isEmpty { count += 1 }
        if !searchCriteria.excludedIngredients.isEmpty { count += 1 }
        if !searchCriteria.dietaryFilters.isEmpty { count += searchCriteria.dietaryFilters.count }
        return count
    }

    // MARK: - Dependencies
    private let repository: RecipesListRepository
    private let navigationService: RecipesListNavigationService

    // MARK: - Private State
    private var allRecipes: [Recipe] = []
    private var searchTask: Task<Void, Never>?

    // MARK: - Initialization
    init(repository: RecipesListRepository, navigationService: RecipesListNavigationService) {
        self.repository = repository
        self.navigationService = navigationService
    }

    // MARK: - Public Methods

    /// Load all recipes from the repository
    func loadRecipes() async {
        searchTask?.cancel()

        state = .loading

        do {
            let recipes = try await repository.fetchRecipes()
            print("RECIPES \(recipes)")
            allRecipes = recipes
            state = .loaded(recipes)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// Perform search with current criteria
    /// Debounced to avoid excessive filtering during typing
    func performSearch() {
        searchTask?.cancel()

        // Debounce search by 300ms
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)

            guard !Task.isCancelled else {
                return
            }

            do {
                let results = try await repository.searchRecipes(criteria: searchCriteria)
                state = .loaded(results)
            } catch {
                state = .error(error.localizedDescription)
            }
        }
    }

    func navigateToRecipeDetails(for recipe: Recipe) {
        navigationService.navigateToRecipeDetail(recipe: recipe)
    }

    /// Update search query and trigger search
    func updateSearchQuery(_ query: String) {
        searchCriteria.query = query
        performSearch()
    }

    func toggleVegetarianFilter() {
        searchCriteria.isVegetarianOnly.toggle()
    }

    func updateServingsFilter(_ range: ClosedRange<Int>?) {
        searchCriteria.servingsRange = range
    }

    func addIncludedIngredient(_ ingredient: String) {
        guard !ingredient.isEmpty && !ingredient.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        searchCriteria.includedIngredients.insert(ingredient)
    }

    func removeIncludedIngredient(_ ingredient: String) {
        searchCriteria.includedIngredients.remove(ingredient)
    }

    func addExcludedIngredient(_ ingredient: String) {
        guard !ingredient.isEmpty else {
            return
        }
        searchCriteria.excludedIngredients.insert(ingredient)
    }

    func removeExcludedIngredient(_ ingredient: String) {
        searchCriteria.excludedIngredients.remove(ingredient)
    }

    func toggleDietaryFilter(_ attribute: DietaryAttribute) {
        if searchCriteria.dietaryFilters.contains(attribute) {
            searchCriteria.dietaryFilters.remove(attribute)
        } else {
            searchCriteria.dietaryFilters.insert(attribute)
        }
    }

    func doneButtonTapped() {
        performSearch()
    }
    
    /// Clear all filters and show all recipes
    func clearFilters() {
        searchCriteria.reset()
        state = .loaded(allRecipes)
    }

    /// Retry loading after an error
    func retry() async {
        await loadRecipes()
    }
}

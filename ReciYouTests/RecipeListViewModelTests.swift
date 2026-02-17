//
//  RecipeListViewModelTests.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Testing
import Foundation
@testable import ReciYou

// MARK: - RecipeListViewModelTests

@Suite("Recipe List ViewModel - State Management")
@MainActor
struct RecipeListViewModelStateTests {

    /// Verifies initial state is idle
    /// Important: Views should not show loading/error on first render
    @Test("Initial state is idle")
    func initialStateIsIdle() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        #expect(sut.state == .idle)
        #expect(!sut.isLoading)
        #expect(sut.recipes.isEmpty)
    }

    /// Verifies error state is set when repository throws
    @Test("Loading failure sets error state")
    func loadingFailureSetsErrorState() async {
        let repository = MockRecipesListRepository()
        repository.shouldThrowError = true
        repository.errorToThrow = RepositoryError.networkError(
            NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet)
        )
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        await sut.loadRecipes()

        // Should be in error state
        if case .error(let message) = sut.state {
            #expect(!message.isEmpty, "Error message should not be empty")
        } else {
            Issue.record("Expected error state")
        }

        #expect(!sut.isLoading)
        #expect(sut.recipes.isEmpty, "Recipes should be empty on error")
    }

    /// Verifies retry functionality recovers from error state
    @Test("Retry after error recovers successfully")
    func retryAfterErrorRecovers() async {
        let repository = MockRecipesListRepository()
        repository.shouldThrowError = true
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        // First load fails
        await sut.loadRecipes()
        #expect(sut.state != .loaded([]))

        // Fix the repository and retry
        repository.shouldThrowError = false
        repository.recipesToReturn = [.mock]

        await sut.retry()

        // Should now be loaded
        #expect(sut.state == .loaded([.mock]))
        #expect(sut.recipes.count == 1)
    }
}

@Suite("Recipe List ViewModel - Search & Filtering")
@MainActor
struct RecipeListViewModelSearchTests {

    /// Verifies search is debounced to avoid excessive calls
    @Test("Search is debounced by 300ms", .timeLimit(.minutes(1)))
    func searchIsDebounced() async throws {
        let repository = MockRecipesListRepository()
        repository.recipesToReturn = [.mock]
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        await sut.loadRecipes()

        // Reset tracking
        repository.searchRecipesCalled = false

        sut.updateSearchQuery("pasta")

        // Should NOT call immediately
        #expect(!repository.searchRecipesCalled, "Search should be debounced")

        // Wait for debounce period (300ms + buffer)
        try await Task.sleep(nanoseconds: 350_000_000)

        // Search called now
        #expect(repository.searchRecipesCalled, "Search should execute after debounce")
        #expect(repository.lastSearchCriteria?.query == "pasta")
    }

    /// Verifies rapid search updates cancel previous searches
    /// Only the last search should execute
    @Test("Rapid search updates cancel previous searches")
    func rapidSearchUpdatesCancelPrevious() async throws {
        let repository = MockRecipesListRepository()
        repository.recipesToReturn = [.mock]
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        await sut.loadRecipes()
        repository.searchRecipesCalled = false

        // Rapid fire search updates
        sut.updateSearchQuery("p")
        sut.updateSearchQuery("pa")
        sut.updateSearchQuery("pas")
        sut.updateSearchQuery("pasta")

        // Wait for debounce
        try await Task.sleep(nanoseconds: 350_000_000)

        #expect(repository.lastSearchCriteria?.query == "pasta")
    }

    /// Verifies clearing filters restores all recipes
    @Test("Clearing filters restores all recipes")
    func clearingFiltersRestoresAllRecipes() async {
        let repository = MockRecipesListRepository()
        repository.recipesToReturn = [.mock, .mockVegan]
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        await sut.loadRecipes()
        #expect(sut.recipes.count == 2)

        sut.updateSearchQuery("specific")

        // Clear filters
        sut.clearFilters()

        // Should show all recipes again
        #expect(sut.recipes.count == 2)
        #expect(sut.searchCriteria.isEmpty)
    }

    /// Verifies filter count is accurate
    @Test("Active filter count is accurate")
    func activeFilterCountIsAccurate() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        #expect(sut.activeFilterCount == 0)
        #expect(!sut.hasActiveFilters)

        sut.searchCriteria.query = "pasta"
        #expect(sut.activeFilterCount == 1)
        #expect(sut.hasActiveFilters)

        sut.searchCriteria.isVegetarianOnly = true
        #expect(sut.activeFilterCount == 2)

        sut.searchCriteria.dietaryFilters.insert(.vegan)
        #expect(sut.activeFilterCount == 3)

        // Clear all
        sut.searchCriteria.reset()
        #expect(sut.activeFilterCount == 0)
        #expect(!sut.hasActiveFilters)
    }

    /// Verifies done button triggers search and only after clicking Done
    @Test("Done button triggers search")
    func doneButtonTriggersSearch() async throws {
        let repository = MockRecipesListRepository()
        repository.recipesToReturn = [.mock]
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        await sut.loadRecipes()
        repository.searchRecipesCalled = false

        sut.searchCriteria.isVegetarianOnly = true

        sut.doneButtonTapped()

        // Wait for debounce
        try await Task.sleep(nanoseconds: 350_000_000)

        #expect(repository.searchRecipesCalled, "Done button should trigger search")
    }

    /// Verifies ingredient filters work correctly
    @Test("Adding and removing ingredients works correctly")
    func addingRemovingIngredientsWorks() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        sut.addIncludedIngredient("tomato")
        #expect(sut.searchCriteria.includedIngredients.contains("tomato"))

        sut.addExcludedIngredient("peanuts")
        #expect(sut.searchCriteria.excludedIngredients.contains("peanuts"))

        // Remove ingredients
        sut.removeIncludedIngredient("tomato")
        sut.removeExcludedIngredient("peanuts")

        #expect(!sut.searchCriteria.includedIngredients.contains("tomato"))
        #expect(!sut.searchCriteria.excludedIngredients.contains("peanuts"))
    }

    /// Verifies empty ingredients are not added - no UI bugs such as empty strings
    @Test("Empty ingredients are not added")
    func emptyIngredientsNotAdded() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        sut.addIncludedIngredient("")
        sut.addIncludedIngredient("   ")
        sut.addExcludedIngredient("")

        #expect(sut.searchCriteria.includedIngredients.isEmpty)
        #expect(sut.searchCriteria.excludedIngredients.isEmpty)
    }

    /// Verifies dietary filter toggling
    @Test("Dietary filter toggling works correctly")
    func dietaryFilterTogglingWorks() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        // Toggle on
        sut.toggleDietaryFilter(.vegan)
        #expect(sut.searchCriteria.dietaryFilters.contains(.vegan))

        // Toggle off
        sut.toggleDietaryFilter(.vegan)
        #expect(!sut.searchCriteria.dietaryFilters.contains(.vegan))

        // Multiple filters
        sut.toggleDietaryFilter(.vegan)
        sut.toggleDietaryFilter(.glutenFree)
        #expect(sut.searchCriteria.dietaryFilters.count == 2)
    }

    /// Verifies servings range filter
    @Test("Servings filter updates correctly")
    func servingsFilterUpdates() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        // Set range
        sut.updateServingsFilter(2...4)
        #expect(sut.searchCriteria.servingsRange == 2...4)

        // Clear range
        sut.updateServingsFilter(nil)
        #expect(sut.searchCriteria.servingsRange == nil)
    }
}

@Suite("Recipe List ViewModel - Navigation")
@MainActor
struct RecipeListViewModelNavigationTests {

    /// Verifies navigation to recipe details
    @Test("Navigating to recipe details calls navigation service")
    func navigatingToDetailsCallsService() {
        let repository = MockRecipesListRepository()
        let navigation = MockNavigationService()
        let sut = RecipeListViewModel(repository: repository, navigationService: navigation)

        let recipe = Recipe.mock
        sut.navigateToRecipeDetails(for: recipe)

        #expect(navigation.navigateToRecipeDetailCalled)
        #expect(navigation.lastRecipeNavigated?.id == recipe.id)
    }
}


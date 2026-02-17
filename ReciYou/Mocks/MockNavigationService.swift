//
//  MockNavigationService.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

/// Mock navigation service for testing navigation calls
@MainActor
final class MockNavigationService: RecipesListNavigationService {
    var navigateToRecipeDetailCalled = false
    var lastRecipeNavigated: Recipe?

    func navigateToRecipeDetail(recipe: Recipe) {
        navigateToRecipeDetailCalled = true
        lastRecipeNavigated = recipe
    }

    func goBack() {}
    func dismiss() {}
    func switchToTab(_ index: Int) {}
}

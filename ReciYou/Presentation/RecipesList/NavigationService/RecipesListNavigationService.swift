//
//  RecipesListNavigation.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

/// Recipe list specific navigation actions
protocol RecipesListNavigationService: BaseNavigationService {
    @MainActor
    func navigateToRecipeDetail(recipe: Recipe)
}

/// Recipe list navigation implementation
class RecipesListNavigation: BaseNavigation, RecipesListNavigationService {
    func navigateToRecipeDetail(recipe: Recipe) {
        recipesListCoordinator?.showRecipeDetail(recipe: recipe)
    }

    // MARK: Private

    private var recipesListCoordinator: RecipeListCoordinator? {
        coordinator as? RecipeListCoordinator
    }
}

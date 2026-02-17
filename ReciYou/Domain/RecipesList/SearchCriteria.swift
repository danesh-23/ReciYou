//
//  SearchCriteria.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import Foundation

/// Encapsulates all search and filter parameters for recipe queries
struct SearchCriteria: Equatable, Sendable {
    var query: String
    var isVegetarianOnly: Bool
    var servingsRange: ClosedRange<Int>?
    var includedIngredients: Set<String>
    var excludedIngredients: Set<String>
    var dietaryFilters: Set<DietaryAttribute>

    init(
        query: String = "",
        isVegetarianOnly: Bool = false,
        servingsRange: ClosedRange<Int>? = nil,
        includedIngredients: Set<String> = [],
        excludedIngredients: Set<String> = [],
        dietaryFilters: Set<DietaryAttribute> = []
    ) {
        self.query = query
        self.isVegetarianOnly = isVegetarianOnly
        self.servingsRange = servingsRange
        self.includedIngredients = includedIngredients
        self.excludedIngredients = excludedIngredients
        self.dietaryFilters = dietaryFilters
    }

    /// Returns true if no filters are active (empty search)
    var isEmpty: Bool {
        query.isEmpty &&
        !isVegetarianOnly &&
        servingsRange == nil &&
        includedIngredients.isEmpty &&
        excludedIngredients.isEmpty &&
        dietaryFilters.isEmpty
    }

    /// Returns true if recipe matches all active criteria
    func matches(_ recipe: Recipe) -> Bool {
        // Text search across title and ingredients
        if !query.isEmpty {
            let searchText = query.lowercased()
            let matchesTitle = recipe.title.lowercased().contains(searchText)
            let ingredientsMatching = recipe.ingredients.filter { $0.name.contains(searchText) }

            guard matchesTitle || !ingredientsMatching.isEmpty else {
                return false
            }
        }

        // Vegetarian filter
        if isVegetarianOnly && !recipe.isVegetarian {
            return false
        }

        // Servings range filter
        if let range = servingsRange {
            guard range.contains(recipe.servings) else {
                return false
            }
        }

        // Dietary attributes filter (recipe must have ALL selected attributes)
        if !dietaryFilters.isEmpty {
            let recipeAttributes = Set(recipe.dietaryAttributes)
            guard dietaryFilters.isSubset(of: recipeAttributes) else {
                return false
            }
        }

        // Included ingredients (recipe must contain ALL)
        if !includedIngredients.isEmpty {
            let recipeIngredientNames = Set(
                recipe.ingredients.map { $0.name.lowercased() }
            )
            guard includedIngredients.allSatisfy({ ingredient in
                recipeIngredientNames.contains { $0.contains(ingredient.lowercased()) }
            }) else {
                return false
            }
        }

        // Excluded ingredients (recipe must contain NONE)
        if !excludedIngredients.isEmpty {
            let recipeIngredientNames = Set(
                recipe.ingredients.map { $0.name.lowercased() }
            )
            guard !excludedIngredients.contains(where: { excluded in
                recipeIngredientNames.contains { $0.contains(excluded.lowercased()) }
            }) else {
                return false
            }
        }

        return true
    }

    /// Clear all filters and search query
    mutating func reset() {
        self = SearchCriteria()
    }
}

// MARK: - Filter Presets
extension SearchCriteria {
    /// Quick filter for vegetarian recipes
    static var vegetarian: SearchCriteria {
        SearchCriteria(isVegetarianOnly: true)
    }

    /// Quick filter for vegan recipes
    static var vegan: SearchCriteria {
        SearchCriteria(dietaryFilters: [.vegan])
    }

    /// Quick filter for quick meals (servings 1-2)
    static var quickMeal: SearchCriteria {
        SearchCriteria(servingsRange: 1...2)
    }
}

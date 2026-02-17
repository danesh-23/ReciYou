//
//  SearchCriteriaTests.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-16.
//

import Foundation
import Testing
@testable import ReciYou

// MARK: - SearchCriteriaTests

struct SearchCriteriaTests {
    let vegetarianRecipe = Recipe(
        id: UUID(),
        title: "Pasta Primavera",
        description: "Fresh vegetable pasta",
        servings: 4,
        ingredients: [
            Ingredient(name: "pasta", amount: "1", unit: "lb"),
            Ingredient(name: "tomatoes", amount: "2", unit: "cups"),
            Ingredient(name: "zucchini", amount: "1", unit: nil)
        ],
        instructions: [
            Instruction(step: 1, text: "Boil water for pasta"),
            Instruction(step: 2, text: "Cook vegetables")
        ],
        dietaryAttributes: [.vegetarian],
        imageURL: nil,
        prepTime: 10,
        cookTime: 20
    )

    let veganRecipe = Recipe(
        id: UUID(),
        title: "Tofu Stir Fry",
        description: "Asian-inspired tofu dish",
        servings: 2,
        ingredients: [
            Ingredient(name: "tofu", amount: "14", unit: "oz"),
            Ingredient(name: "soy sauce", amount: "2", unit: "tbsp"),
            Ingredient(name: "garlic", amount: "3", unit: "cloves")
        ],
        instructions: [
            Instruction(step: 1, text: "Press tofu to remove water"),
            Instruction(step: 2, text: "Stir fry with vegetables")
        ],
        dietaryAttributes: [.vegan, .vegetarian],
        imageURL: nil,
        prepTime: 15,
        cookTime: 10
    )

    let meatRecipe = Recipe(
        id: UUID(),
        title: "Beef Stew",
        description: "Hearty beef stew",
        servings: 6,
        ingredients: [
            Ingredient(name: "beef chuck", amount: "2", unit: "lbs"),
            Ingredient(name: "potatoes", amount: "4", unit: nil),
            Ingredient(name: "nuts", amount: "1", unit: "handful")
        ],
        instructions: [
            Instruction(step: 1, text: "Brown the beef in a large pot"),
            Instruction(step: 2, text: "Add vegetables and simmer")
        ],
        dietaryAttributes: [],
        imageURL: nil,
        prepTime: 20,
        cookTime: 120
    )

    @Test("Empty criteria matches all recipes")
    func testEmptyCriteriaMatchesAll() {
        let criteria = SearchCriteria()

        #expect(criteria.isEmpty)
        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(criteria.matches(meatRecipe))
    }

    @Test("Query search matches recipe title")
    func testQueryMatchesTitle() {
        let criteria = SearchCriteria(query: "pasta")

        #expect(criteria.matches(vegetarianRecipe))
        #expect(!criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Query search matches any of the ingredients")
    func testQueryMatchesContainsIngredient() {
        let criteria = SearchCriteria(query: "potatoes")

        #expect(criteria.matches(vegetarianRecipe) == false)
        #expect(criteria.matches(veganRecipe) == false)
        #expect(criteria.matches(meatRecipe))
    }

    @Test("Query search is case insensitive")
    func testQueryCaseInsensitive() {
        let criteria = SearchCriteria(query: "PASTA")

        #expect(criteria.matches(vegetarianRecipe))
    }

    @Test("Vegetarian filter matches only vegetarian recipes")
    func testVegetarianFilter() {
        let criteria = SearchCriteria(isVegetarianOnly: true)

        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe)) // Vegan is also vegetarian
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Servings filter matches recipes within range")
    func testServingsFilter() {
        let criteria = SearchCriteria(servingsRange: 2...4)

        #expect(criteria.matches(vegetarianRecipe)) // 4 servings
        #expect(criteria.matches(veganRecipe)) // 2 servings
        #expect(!criteria.matches(meatRecipe)) // 6 servings
    }

    @Test("Servings filter with single value")
    func testServingsSingleValue() {
        let criteria = SearchCriteria(servingsRange: 6...6)

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(!criteria.matches(veganRecipe))
        #expect(criteria.matches(meatRecipe))
    }

    @Test("Dietary filter matches vegan recipes")
    func testDietaryFilterVegan() {
        let criteria = SearchCriteria(dietaryFilters: [.vegan])

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Multiple dietary filters require ALL attributes")
    func testMultipleDietaryFilters() {
        let criteria = SearchCriteria(dietaryFilters: [.vegan, .vegetarian])

        #expect(!criteria.matches(vegetarianRecipe)) // Only vegetarian
        #expect(criteria.matches(veganRecipe)) // Both vegan and vegetarian
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Include ingredient filter matches recipes containing ingredient")
    func testIncludedIngredients() {
        let criteria = SearchCriteria(includedIngredients: ["tofu"])

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Include ingredient filter with multiple ingredients requires ALL")
    func testMultipleIncludedIngredients() {
        let criteria = SearchCriteria(includedIngredients: ["tofu", "garlic"])

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Include ingredient filter with partial match")
    func testIncludedIngredientsPartialMatch() {
        let criteria = SearchCriteria(includedIngredients: ["beef"])

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(!criteria.matches(veganRecipe))
        #expect(criteria.matches(meatRecipe)) // Contains "beef chuck"
    }

    @Test("Exclude ingredient filter matches recipes NOT containing ingredient")
    func testExcludedIngredients() {
        let criteria = SearchCriteria(excludedIngredients: ["nuts"])

        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Exclude ingredient filter with multiple ingredients")
    func testMultipleExcludedIngredients() {
        let criteria = SearchCriteria(excludedIngredients: ["nuts", "dairy"])

        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe)) // Contains nuts
    }

    @Test("Combined query and vegetarian filter")
    func testCombinedQueryAndVegetarian() {
        let criteria = SearchCriteria(query: "pasta", isVegetarianOnly: true)

        #expect(criteria.matches(vegetarianRecipe))
        #expect(!criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Combined servings and dietary filter")
    func testCombinedServingsAndDietary() {
        let criteria = SearchCriteria(
            servingsRange: 1...4,
            dietaryFilters: [.vegetarian]
        )

        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("All filters combined")
    func testAllFiltersCombined() {
        let criteria = SearchCriteria(
            query: "tofu",
            isVegetarianOnly: true,
            servingsRange: 1...3,
            includedIngredients: ["tofu"],
            excludedIngredients: ["nuts"],
            dietaryFilters: [.vegan]
        )

        #expect(!criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Empty query string is treated as no filter")
    func testEmptyQueryString() {
        let criteria = SearchCriteria(query: "")

        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(criteria.matches(meatRecipe))
    }

    @Test("Reset clears all criteria")
    func testReset() {
        var criteria = SearchCriteria(
            query: "test",
            isVegetarianOnly: true,
            servingsRange: 2...4,
            includedIngredients: ["tofu"],
            excludedIngredients: ["nuts"],
            dietaryFilters: [.vegan]
        )

        criteria.reset()

        #expect(criteria.isEmpty)
        #expect(criteria.query.isEmpty)
        #expect(!criteria.isVegetarianOnly)
        #expect(criteria.servingsRange == nil)
        #expect(criteria.includedIngredients.isEmpty)
        #expect(criteria.excludedIngredients.isEmpty)
        #expect(criteria.dietaryFilters.isEmpty)
    }

    @Test("Vegetarian preset filter works correctly")
    func testVegetarianPreset() {
        let criteria = SearchCriteria.vegetarian

        #expect(criteria.isVegetarianOnly)
        #expect(criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }

    @Test("Vegan preset filter works correctly")
    func testVeganPreset() {
        let criteria = SearchCriteria.vegan

        #expect(criteria.dietaryFilters.contains(.vegan))
        #expect(!criteria.matches(vegetarianRecipe))
        #expect(criteria.matches(veganRecipe))
        #expect(!criteria.matches(meatRecipe))
    }
}

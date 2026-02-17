//
//  Recipe.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-14.
//

import Foundation

/// Core recipe entity representing a dish with ingredients, instructions, and metadata
struct Recipe: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let title: String
    let description: String
    let servings: Int
    let ingredients: [Ingredient]
    let instructions: [Instruction]
    let dietaryAttributes: [DietaryAttribute]
    let imageURL: String?
    let prepTime: Int? // minutes
    let cookTime: Int? // minutes

    /// Total time to prepare and cook the recipe
    var totalTime: Int? {
        guard let prep = prepTime, let cook = cookTime else {
            return nil
        }
        return prep + cook
    }

    var isVegetarian: Bool {
        dietaryAttributes.contains(.vegetarian)
    }

    var isVegan: Bool {
        dietaryAttributes.contains(.vegan)
    }
}

// MARK: - Preview Helpers
extension Recipe {
    /// Mock recipe for previews and testing
    static let mock = Recipe(
        id: UUID(),
        title: "Classic Margherita Pizza",
        description: "A simple yet delicious Italian pizza with fresh tomatoes, mozzarella, and basil",
        servings: 4,
        ingredients: [
            Ingredient(name: "pizza dough", amount: "1", unit: "lb"),
            Ingredient(name: "tomato sauce", amount: "1", unit: "cup"),
            Ingredient(name: "fresh mozzarella", amount: "8", unit: "oz"),
            Ingredient(name: "fresh basil", amount: "1", unit: "handful")
        ],
        instructions: [
            Instruction(step: 1, text: "Preheat oven to 475°F"),
            Instruction(step: 2, text: "Roll out pizza dough on a floured surface"),
            Instruction(step: 3, text: "Spread tomato sauce evenly over dough"),
            Instruction(step: 4, text: "Add torn mozzarella pieces"),
            Instruction(step: 5, text: "Bake for 12-15 minutes until crust is golden"),
            Instruction(step: 6, text: "Top with fresh basil and serve")
        ],
        dietaryAttributes: [.vegetarian],
        imageURL: "pizza",
        prepTime: 15,
        cookTime: 15
    )

    static let mockVegan = Recipe(
        id: UUID(),
        title: "Chickpea Buddha Bowl",
        description: "Nutritious vegan bowl with roasted chickpeas, quinoa, and vegetables",
        servings: 2,
        ingredients: [
            Ingredient(name: "chickpeas", amount: "1", unit: "can"),
            Ingredient(name: "quinoa", amount: "1", unit: "cup"),
            Ingredient(name: "kale", amount: "2", unit: "cups")
        ],
        instructions: [
            Instruction(step: 1, text: "Cook quinoa according to package"),
            Instruction(step: 2, text: "Roast chickpeas with spices"),
            Instruction(step: 3, text: "Massage and sauté kale"),
            Instruction(step: 4, text: "Assemble bowl and drizzle with tahini")
        ],
        dietaryAttributes: [.vegan, .vegetarian, .glutenFree],
        imageURL: "bowl",
        prepTime: 10,
        cookTime: 20
    )
}

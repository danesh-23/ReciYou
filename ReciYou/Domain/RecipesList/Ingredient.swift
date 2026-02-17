//
//  Ingredient.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - Ingredient
struct Ingredient: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let amount: String
    let unit: String?

    /// Full display string for the ingredient
    var displayText: String {
        if let unit = unit {
            return "\(amount) \(unit) \(name)"
        }
        return "\(amount) \(name)"
    }

    init(id: UUID = UUID(), name: String, amount: String, unit: String? = nil) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
    }
}

//
//  DietaryAttribute.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - DietaryAttribute
enum DietaryAttribute: String, Codable, Hashable, CaseIterable, Sendable {
    case vegetarian
    case vegan
    case glutenFree = "gluten_free"
    case dairyFree = "dairy_free"
    case nutFree = "nut_free"
    case lowCarb = "low_carb"
    case keto
    case paleo

    var displayName: String {
        return switch self {
        case .vegetarian: "Vegetarian"
        case .vegan: "Vegan"
        case .glutenFree: "Gluten-Free"
        case .dairyFree: "Dairy-Free"
        case .nutFree: "Nut-Free"
        case .lowCarb: "Low-Carb"
        case .keto: "Keto"
        case .paleo: "Paleo"
        }
    }

    var icon: String {
        return switch self {
        case .vegetarian: "leaf.fill"
        case .vegan: "leaf.circle.fill"
        case .glutenFree: "g.circle.fill"
        case .dairyFree: "d.circle.fill"
        case .nutFree: "n.circle.fill"
        case .lowCarb: "chart.line.downtrend.xyaxis"
        case .keto: "k.circle.fill"
        case .paleo: "p.circle.fill"
        }
    }
}

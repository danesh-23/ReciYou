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
        switch self {
        case .vegetarian: return "Vegetarian"
        case .vegan: return "Vegan"
        case .glutenFree: return "Gluten-Free"
        case .dairyFree: return "Dairy-Free"
        case .nutFree: return "Nut-Free"
        case .lowCarb: return "Low-Carb"
        case .keto: return "Keto"
        case .paleo: return "Paleo"
        }
    }

    var icon: String {
        switch self {
        case .vegetarian: return "leaf.fill"
        case .vegan: return "leaf.circle.fill"
        case .glutenFree: return "g.circle.fill"
        case .dairyFree: return "d.circle.fill"
        case .nutFree: return "n.circle.fill"
        case .lowCarb: return "chart.line.downtrend.xyaxis"
        case .keto: return "k.circle.fill"
        case .paleo: return "p.circle.fill"
        }
    }
}

//
//  FoodRecipeSummary.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

struct FeedRecipeSummary: Equatable, Hashable, Sendable {
    let id: String
    let title: String
    let thumbnailURL: String?
    let totalTime: Int?
    let difficulty: String?
    let dietaryAttributes: [DietaryAttribute]
}

extension FeedRecipeSummary: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case thumbnailURL = "thumbnail_url"
        case totalTime = "total_time"
        case difficulty
        case dietaryAttributes = "dietary_attributes"
    }
}

extension FeedRecipeSummary {
    static let mock = FeedRecipeSummary(
        id: "recipe-001",
        title: "Classic Carbonara",
        thumbnailURL: "https://example.com/carbonara-thumb.jpg",
        totalTime: 25,
        difficulty: "easy",
        dietaryAttributes: [.vegetarian]
    )

    static let mockVegan = FeedRecipeSummary(
        id: "recipe-002",
        title: "Vegan Buddha Bowl",
        thumbnailURL: "https://example.com/buddha-thumb.jpg",
        totalTime: 35,
        difficulty: "medium",
        dietaryAttributes: [.vegan, .glutenFree]
    )
}

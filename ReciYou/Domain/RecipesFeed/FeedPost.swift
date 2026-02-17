//
//  FeedPost.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Foundation

/// A single post in the recipe feed - represents a user sharing a recipe moment
struct FeedPost: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let author: FeedAuthor
    let recipe: FeedRecipeSummary
    let caption: String?
    let imageURL: String?
    let postedAt: Date
    let likes: Int
    let commentCount: Int
    let isLikedByCurrentUser: Bool
    let tags: [String]

    var formattedTimeAgo: String {
        RelativeDateTimeFormatter().localizedString(for: postedAt, relativeTo: .now)
    }
}

extension FeedPost: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case author
        case recipe
        case caption
        case imageURL = "image_url"
        case postedAt = "posted_at"
        case likes
        case commentCount = "comment_count"
        case isLikedByCurrentUser = "is_liked"
        case tags
    }
}

extension FeedPost {
    static let mock = FeedPost(
        id: "post-001",
        author: .mock,
        recipe: .mock,
        caption: "Made this carbonara last night and it was absolutely perfect 🍝",
        imageURL: "https://example.com/carbonara.jpg",
        postedAt: Date().addingTimeInterval(-3600),
        likes: 142,
        commentCount: 18,
        isLikedByCurrentUser: false,
        tags: ["pasta", "italian", "weeknight"]
    )

    static let mockVegan = FeedPost(
        id: "post-002",
        author: .mockChef,
        recipe: .mockVegan,
        caption: "Plant-based never looked this good 🌱",
        imageURL: "https://example.com/buddha-bowl.jpg",
        postedAt: Date().addingTimeInterval(-7200),
        likes: 89,
        commentCount: 12,
        isLikedByCurrentUser: true,
        tags: ["vegan", "healthy", "bowls"]
    )
}

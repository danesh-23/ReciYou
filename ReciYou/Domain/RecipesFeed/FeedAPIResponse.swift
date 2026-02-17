//
//  FeedAPIResponse.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Foundation

/// Raw API response wrapper - keeps API shape separate from domain model
struct FeedAPIResponse: Codable {
    let data: [FeedPostDTO]
    let pagination: PaginationDTO?
}

struct PaginationDTO: Codable {
    let nextCursor: String?
    let hasMore: Bool

    enum CodingKeys: String, CodingKey {
        case nextCursor = "next_cursor"
        case hasMore = "has_more"
    }
}

struct FeedPostDTO: Codable {
    let id: String
    let author: FeedAuthorDTO
    let recipe: FeedRecipeSnapshotDTO
    let caption: String?
    let imageURL: String?
    let postedAt: String // ISO 8601 string from API
    let likes: Int
    let commentCount: Int
    let isLikedByCurrentUser: Bool
    let tags: [String]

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

struct FeedAuthorDTO: Codable {
    let id: String
    let displayName: String
    let avatarURL: String?
    let isVerified: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case isVerified = "is_verified"
    }
}

struct FeedRecipeSnapshotDTO: Codable {
    let id: String
    let title: String
    let thumbnailURL: String?
    let totalTime: Int?
    let difficulty: String?
    let dietaryAttributes: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case thumbnailURL = "thumbnail_url"
        case totalTime = "total_time"
        case difficulty
        case dietaryAttributes = "dietary_attributes"
    }
}

// MARK: - DTO → Domain Mapping

extension FeedPostDTO {
    func toDomain(dateFormatter: ISO8601DateFormatter = ISO8601DateFormatter()) -> FeedPost? {
        guard let date = dateFormatter.date(from: postedAt) else {
            return nil
        }

        return FeedPost(
            id: id,
            author: author.toDomain(),
            recipe: recipe.toDomain(),
            caption: caption,
            imageURL: imageURL,
            postedAt: date,
            likes: likes,
            commentCount: commentCount,
            isLikedByCurrentUser: isLikedByCurrentUser,
            tags: tags
        )
    }
}

extension FeedAuthorDTO {
    func toDomain() -> FeedAuthor {
        FeedAuthor(
            id: id,
            displayName: displayName,
            avatarURL: avatarURL,
            isVerified: isVerified
        )
    }
}

extension FeedRecipeSnapshotDTO {
    func toDomain() -> FeedRecipeSummary {
        let attributes = dietaryAttributes.compactMap {
            DietaryAttribute(rawValue: $0)
        }

        return FeedRecipeSummary(
            id: id,
            title: title,
            thumbnailURL: thumbnailURL,
            totalTime: totalTime,
            difficulty: difficulty,
            dietaryAttributes: attributes
        )
    }
}

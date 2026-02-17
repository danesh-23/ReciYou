//
//  FeedAuthor.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

struct FeedAuthor: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let displayName: String
    let avatarURL: String?
    let isVerified: Bool
}

extension FeedAuthor: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case isVerified = "is_verified"
    }
}

extension FeedAuthor {
    static let mock = FeedAuthor(
        id: "user-001",
        displayName: "Sarah Chen",
        avatarURL: "https://example.com/sarah.jpg",
        isVerified: false
    )

    static let mockChef = FeedAuthor(
        id: "user-002",
        displayName: "Chef Marco",
        avatarURL: "https://example.com/marco.jpg",
        isVerified: true
    )
}

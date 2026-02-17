//
//  FeedRepository.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Foundation

/// Defines the contract for fetching feed data
protocol RecipesFeedRepository: Sendable {

    /// Fetch the initial page of feed posts
    /// - Parameter count: Number of posts to fetch
    /// - Throws: FeedRepositoryError
    func fetchFeed(count: Int) async throws -> [FeedPost]

    /// Fetch the next page of feed posts for pagination
    /// - Parameters:
    ///   - count: Number of posts per page
    ///   - after: The cursor/ID to paginate from
    /// - Throws: FeedRepositoryError
    func fetchNextPage(count: Int, after postID: String) async throws -> [FeedPost]
}

enum RecipesFeedRepositoryError: LocalizedError {
    case fileNotFound(String)
    case decodingFailed(Error)
    case networkError(Error)
    case invalidData
    case noMorePages

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let filename):
            return "Could not find feed data file: \(filename)"
        case .decodingFailed(let error):
            return "Failed to decode feed data: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidData:
            return "The feed data format is invalid"
        case .noMorePages:
            return "No more posts to load"
        }
    }
}

/// Network-backed feed repository - not ready but can be subbed out with acc API details
final class RemoteFeedRepository<Remote: API>: RecipesFeedRepository
    where Remote.Endpoint == RecipesFeedEndpoint {

    // MARK: Lifecycle

    init(remote: Remote = APIImpl<RecipesFeedEndpoint>()) {
        self.remote = remote
    }

    func fetchFeed(count: Int) async throws -> [FeedPost] {
        let endpoint = RecipesFeedEndpoint.feed(count: count)
        let response: FeedAPIResponse = try await remote.request(endpoint)
        return mapToDomain(response.data)
    }

    func fetchNextPage(count: Int, after postID: String) async throws -> [FeedPost] {
        let endpoint = RecipesFeedEndpoint.feedPage(count: count, after: postID)
        let response: FeedAPIResponse = try await remote.request(endpoint)

        guard !response.data.isEmpty else {
            throw RecipesFeedRepositoryError.noMorePages
        }

        return mapToDomain(response.data)
    }

    // MARK: Private

    private let remote: Remote

    private func mapToDomain(_ dtos: [FeedPostDTO]) -> [FeedPost] {
        // Drop any posts that fail mapping (e.g. malformed date) rather than crashing
        // could also update this to use a custom init so can use native JSONDecoder.decode
        dtos.compactMap {
            $0.toDomain(dateFormatter: ISO8601DateFormatter())
        }
    }
}

/// JSON-based implementation of FeedRepository
/// Reads feed data from a bundled JSON file
final class JSONFeedRepository: RecipesFeedRepository {

    // MARK: Lifecycle

    init(filename: String = "feed", bundle: Bundle = .main) {
        self.filename = filename
        self.bundle = bundle
    }

    func fetchFeed(count: Int) async throws -> [FeedPost] {
        let allPosts = try loadAllPosts()
        return Array(allPosts.prefix(count))
    }

    func fetchNextPage(count: Int, after postID: String) async throws -> [FeedPost] {
        let allPosts = try loadAllPosts()

        guard let startIndex = allPosts.firstIndex(where: { $0.id == postID }) else {
            throw RecipesFeedRepositoryError.noMorePages
        }

        let nextIndex = allPosts.index(after: startIndex)
        guard nextIndex < allPosts.endIndex else {
            throw RecipesFeedRepositoryError.noMorePages
        }

        let remaining = allPosts[nextIndex...]
        let page = Array(remaining.prefix(count))

        guard !page.isEmpty else {
            throw RecipesFeedRepositoryError.noMorePages
        }

        return page
    }

    // MARK: Private

    private let filename: String
    private let bundle: Bundle

    private func loadAllPosts() throws -> [FeedPost] {
        guard let url = bundle.url(forResource: filename, withExtension: "json") else {
            throw RecipesFeedRepositoryError.fileNotFound("\(filename).json")
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            // JSON file uses the same shape as API response
            let dtos = try decoder.decode([FeedPostDTO].self, from: data)
            return dtos.compactMap {
                $0.toDomain(dateFormatter: ISO8601DateFormatter())
            }
        } catch let error as DecodingError {
            throw RecipesFeedRepositoryError.decodingFailed(error)
        } catch {
            throw RecipesFeedRepositoryError.invalidData
        }
    }
}


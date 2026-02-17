//
//  RecipesFeedViewModel.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import Foundation
import Observation

// MARK: - RecipeFeedState

enum RecipeFeedState: Equatable {
    case idle
    case loading
    case loaded([FeedPost])
    case loadingMore([FeedPost]) // Has content but loading next page
    case error(String)

    var posts: [FeedPost] {
        switch self {
        case .loaded(let posts), .loadingMore(let posts):
            return posts
        default:
            return []
        }
    }

    var isInitialLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }

    var isLoadingMore: Bool {
        if case .loadingMore = self {
            return true
        }
        return false
    }

    var errorMessage: String? {
        if case .error(let message) = self {
            return message
        }
        return nil
    }

    var hasPosts: Bool {
        !posts.isEmpty
    }
}

// MARK: - RecipeFeedViewModel

@MainActor
@Observable
final class RecipeFeedViewModel {

    // MARK: - State

    private(set) var state: RecipeFeedState = .idle
    private(set) var hasMorePages = true

    // MARK: - Computed Properties

    var posts: [FeedPost] {
        state.posts
    }
    var isInitialLoading: Bool {
        state.isInitialLoading
    }
    var isLoadingMore: Bool {
        state.isLoadingMore
    }
    var errorMessage: String? {
        state.errorMessage
    }

    // MARK: - Configuration

    private let pageSize = 5

    // MARK: - Dependencies

    private let repository: RecipesFeedRepository
    private let navigationService: RecipeFeedNavigationService

    // MARK: - Private State

    private var refreshTask: Task<Void, Never>?
    private var paginationTask: Task<Void, Never>?

    // MARK: - Initialization

    init(
        repository: RecipesFeedRepository,
        navigationService: RecipeFeedNavigationService
    ) {
        self.repository = repository
        self.navigationService = navigationService
    }

    // MARK: - Public Interface

    /// Initial or refresh load - cancels any in-flight requests
    func loadFeed() async {
        refreshTask?.cancel()
        paginationTask?.cancel()
        hasMorePages = true
        state = .loading

        do {
            let posts = try await repository.fetchFeed(count: pageSize)
            state = .loaded(posts)
            hasMorePages = posts.count >= pageSize
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// Pull-to-refresh - same as load but semantically distinct
    func refresh() async {
        await loadFeed()
    }

    /// Loads the next page when user approaches the bottom of the feed
    /// - Parameter post: The post that triggered the load-more threshold
    func loadMoreIfNeeded(for post: FeedPost) {
        // Only trigger when within the last 5 posts
        guard
            hasMorePages,
            !state.isLoadingMore,
            let lastPost = posts.last,
            isNearEnd(post: post, lastPost: lastPost)
        else {
            return
        }

        paginationTask?.cancel()
        paginationTask = Task {
            await loadNextPage()
        }
    }

    func navigateToPostDetail(for post: FeedPost) {
        navigationService.navigateToPostDetail(post: post)
    }

    func navigateToAuthorProfile(for author: FeedAuthor) {
        navigationService.navigateToAuthorProfile(author: author)
    }

    func navigateToRecipeDetail(for recipe: FeedRecipeSummary) {
        navigationService.navigateToRecipeFromFeed(recipe: recipe)
    }

    func retry() async {
        await loadFeed()
    }

    // MARK: - Private

    private func loadNextPage() async {
        guard let lastPost = posts.last else {
            return
        }

        let currentPosts = posts
        state = .loadingMore(currentPosts)

        do {
            let newPosts = try await repository.fetchNextPage(
                count: pageSize,
                after: lastPost.id
            )
            state = .loaded(currentPosts + newPosts)
            hasMorePages = newPosts.count >= pageSize
        } catch RecipesFeedRepositoryError.noMorePages {
            hasMorePages = false
            state = .loaded(currentPosts) // Restore without showing error
        } catch {
            state = .loaded(currentPosts) // Restore current posts on failure
        }
    }

    /// Threshold: trigger load when the post is in the last 5 items
    private func isNearEnd(post: FeedPost, lastPost: FeedPost) -> Bool {
        guard let currentIndex = posts.firstIndex(where: { $0.id == post.id }),
              let lastIndex = posts.firstIndex(where: { $0.id == lastPost.id })
        else {
            return false
        }

        return lastIndex - currentIndex <= 5
    }
}

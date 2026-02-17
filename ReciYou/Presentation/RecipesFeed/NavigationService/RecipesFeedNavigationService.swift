//
//  RecipesFeedRepository.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-17.
//

import SwiftUI

protocol RecipeFeedNavigationService: BaseNavigationService {
    @MainActor func navigateToPostDetail(post: FeedPost)
    @MainActor func navigateToAuthorProfile(author: FeedAuthor)
    @MainActor func navigateToRecipeFromFeed(recipe: FeedRecipeSummary)
}


final class RecipeFeedNavigation: BaseNavigation, RecipeFeedNavigationService {

    func navigateToPostDetail(post: FeedPost) {
        recipeFeedCoordinator?.showPostDetail(post: post)
    }

    func navigateToAuthorProfile(author: FeedAuthor) {
        recipeFeedCoordinator?.showAuthorProfile(author: author)
    }

    func navigateToRecipeFromFeed(recipe: FeedRecipeSummary) {
        recipeFeedCoordinator?.showRecipeFromFeed(recipe: recipe)
    }

    // MARK: Private

    private var recipeFeedCoordinator: RecipeFeedCoordinator? {
        coordinator as? RecipeFeedCoordinator
    }
}

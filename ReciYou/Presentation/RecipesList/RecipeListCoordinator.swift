//
//  RecipeListCoordinator.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI
import UIKit

// MARK: - RecipeListCoordinator

/// Recipes tab coordinator
final class RecipeListCoordinator: NSObject, Coordinator {

    // MARK: Lifecycle

    override init() {
        navigationController = UINavigationController()
        super.init()
        navigationController.delegate = self
    }

    // MARK: Internal

    let navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    weak var finishDelegate: CoordinatorFinishDelegate?

    func start() {
        showRecipesList()
    }

    func finish() {
        removeAllChildCoordinators()
        finishDelegate?.coordinatorDidFinish(childCoordinator: self)
    }

    // MARK: Private

    private func showRecipesList() {
        let navigationService = RecipesListNavigation(coordinator: self)
        let repository = JSONRecipesListRepository()
        let recipesListView = RecipesListView(viewModel: .init(repository: repository, navigationService: navigationService))

        let hostingController = UIHostingController(rootView: recipesListView)
        navigationController.pushViewController(hostingController, animated: true)
    }

    func showRecipeDetail(recipe: Recipe) {
        let recipeDetailView = RecipeDetailView(recipe: recipe)

        let hostingController = UIHostingController(rootView: recipeDetailView)
        navigationController.pushViewController(hostingController, animated: true)

    }
}

// MARK: UINavigationControllerDelegate

extension RecipeListCoordinator: UINavigationControllerDelegate {
    func navigationController(_: UINavigationController, didShow _: UIViewController, animated _: Bool) {
        // Handle back button navigation cleanup if needed
    }
}

final class RecipeFeedCoordinator: NSObject, Coordinator {

    // MARK: Lifecycle

    override init() {
        navigationController = UINavigationController()
        super.init()
        navigationController.delegate = self
    }

    // MARK: Internal

    let navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    weak var finishDelegate: CoordinatorFinishDelegate?

    func start() {
        showRecipesFeed()
    }

    func finish() {
        removeAllChildCoordinators()
        finishDelegate?.coordinatorDidFinish(childCoordinator: self)
    }

    func showPostDetail(post: FeedPost) {
        let detailView = Text("Feed Detail View").font(.title).padding(16)

        let hostingController = UIHostingController(rootView: detailView)
        navigationController.pushViewController(hostingController, animated: true)
    }

    func showAuthorProfile(author: FeedAuthor) {
        let detailView = Text("Author Profile View").font(.title).padding(16)

        let hostingController = UIHostingController(rootView: detailView)
        navigationController.pushViewController(hostingController, animated: true)    }

    func showRecipeFromFeed(recipe: FeedRecipeSummary) {
        let detailView = Text("Feed Recipe Summary").font(.title).padding(16)

        let hostingController = UIHostingController(rootView: detailView)
        navigationController.pushViewController(hostingController, animated: true)    }

    // MARK: Private

    private var feedNavigation: RecipeFeedNavigation?

    // MARK: Private

    private func showRecipesFeed() {
        let navigation = RecipeFeedNavigation(coordinator: self)
        let repository = JSONFeedRepository() // Swap to RemoteFeedRepository for production
        let viewModel = RecipeFeedViewModel(repository: repository, navigationService: navigation)
        let view = RecipeFeedView(viewModel: viewModel)
        let hostingController = UIHostingController(rootView: view)
        navigationController.setViewControllers([hostingController], animated: false)
    }
}

extension RecipeFeedCoordinator: UINavigationControllerDelegate {
    func navigationController(_: UINavigationController, didShow _: UIViewController, animated _: Bool) {
        // Handle back button navigation cleanup if needed
    }
}

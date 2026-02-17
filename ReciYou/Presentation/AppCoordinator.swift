//
//  AppCoordinator.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import CoreData
import UIKit

// MARK: - AppCoordinator

/// Root coordinator that manages the entire app
@MainActor
final class AppCoordinator: Coordinator {

    // MARK: Lifecycle

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    // MARK: Internal

    let navigationController: UINavigationController
    var childCoordinators: [Coordinator] = []
    weak var finishDelegate: CoordinatorFinishDelegate?

    func start() {
        setupTabBarWithCoordinators()
        navigationController.setViewControllers([tabBarController], animated: false)
    }

    func finish() {
        removeAllChildCoordinators()
    }

    // MARK: Private

    /// Tab bar controller that holds all tabs
    private lazy var tabBarController = UITabBarController()

    /// Individual tab coordinators
    private var recipeListCoordinator: RecipeListCoordinator!
    private var recipeFeedCoordinator: RecipeFeedCoordinator!

    private func setupTabBarWithCoordinators() {
        recipeListCoordinator = RecipeListCoordinator()
        recipeFeedCoordinator = RecipeFeedCoordinator()

        // Set up parent-child relationships
        recipeListCoordinator.finishDelegate = self
        recipeFeedCoordinator.finishDelegate = self

        addChildCoordinator(recipeListCoordinator)
        addChildCoordinator(recipeFeedCoordinator)

        // Start each coordinator (creates their root views)
        recipeListCoordinator.start()
        recipeFeedCoordinator.start()

        tabBarController.viewControllers = [
            recipeListCoordinator.navigationController,
            recipeFeedCoordinator.navigationController
        ]

        setupTabBarItems()
    }

    private func setupTabBarItems() {
        recipeListCoordinator.navigationController.tabBarItem = UITabBarItem(
            title: "Recipes",
            image: UIImage(systemName: "magnifyingglass.circle"),
            selectedImage: UIImage(systemName: "magnifyingglass.circle.fill"))

        recipeFeedCoordinator.navigationController.tabBarItem = UITabBarItem(
            title: "Feed",
            image: UIImage(systemName: "book.pages"),
            selectedImage: UIImage(systemName: "book.pages.fill"))
    }
}

// MARK: CoordinatorFinishDelegate

extension AppCoordinator: CoordinatorFinishDelegate {
    func coordinatorDidFinish(childCoordinator: Coordinator) {
        removeChildCoordinator(childCoordinator)
    }
}

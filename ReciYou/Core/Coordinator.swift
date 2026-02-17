//
//  Coordinator.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation
import UIKit

// MARK: - Coordinator

@MainActor
protocol Coordinator: AnyObject {
    var navigationController: UINavigationController { get }
    var childCoordinators: [Coordinator] { get set }
    var finishDelegate: CoordinatorFinishDelegate? { get set }

    func start()
    func finish()
}

// MARK: - CoordinatorFinishDelegate

/// Delegate for coordinator lifecycle
protocol CoordinatorFinishDelegate: AnyObject {
    @MainActor
    func coordinatorDidFinish(childCoordinator: Coordinator)
}

/// Extension for child coordinator management
extension Coordinator {
    func addChildCoordinator(_ coordinator: Coordinator) {
        childCoordinators.append(coordinator)
    }

    func removeChildCoordinator(_ coordinator: Coordinator) {
        childCoordinators = childCoordinators.filter { $0 !== coordinator }
    }

    func removeAllChildCoordinators() {
        childCoordinators.removeAll()
    }
}

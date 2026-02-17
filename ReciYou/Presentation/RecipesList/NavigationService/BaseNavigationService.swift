//
//  BaseNavigation.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import Foundation

// MARK: - BaseNavigationService

/// Base navigation protocol - ONLY common actions that every screen might need
@MainActor
protocol BaseNavigationService: AnyObject {
    func goBack()
    func dismiss()
    func switchToTab(_ index: Int)
}

// MARK: - BaseNavigation

/// Default implementation for common navigation actions
class BaseNavigation: BaseNavigationService {

    // MARK: Lifecycle

    init(coordinator: Coordinator) {
        self.coordinator = coordinator
    }

    // MARK: Internal

    weak var coordinator: Coordinator?

    func goBack() {
        coordinator?.navigationController.popViewController(animated: true)
    }

    func dismiss() {
        coordinator?.navigationController.dismiss(animated: true, completion: nil)
    }

    func switchToTab(_ index: Int) {
        coordinator?.navigationController.tabBarController?.selectedIndex = index
    }
}

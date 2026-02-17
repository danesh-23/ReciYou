//
//  SceneDelegate.swift
//  ReciYou
//
//  Created by Danesh Rajasolan on 2026-02-15.
//

import SwiftUI
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // MARK: Internal

    var window: UIWindow?
    var appCoordinator: AppCoordinator?

    func scene(
        _ scene: UIScene,
        willConnectTo _: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions) {
            guard let windowScene = (scene as? UIWindowScene) else {
                return
            }

            window = UIWindow(windowScene: windowScene)
            // Create root navigation controller
            let navigationController = UINavigationController()
            navigationController.setNavigationBarHidden(true, animated: true)

            // Create main app coordinator
            appCoordinator = AppCoordinator(navigationController: navigationController)

            // Set window root and start app
            window?.rootViewController = navigationController
            window?.makeKeyAndVisible()

            // Start the coordinator - sets up the tab structure
            appCoordinator?.start()

            // Handle any initial deep links
            if !connectionOptions.urlContexts.isEmpty {
                // Handle URLs here
            }
        }

    func sceneDidEnterBackground(_: UIScene) {
        // Save Core Data changes when app goes to background
//        saveCoreDataChanges()
    }
}

//
//  SceneDelegate.swift
//  RecipesAppProjectClean
//
//  Created by Varun Thota on 2/28/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Create the window
        let window = UIWindow(windowScene: windowScene)

        // Load Main.storyboard
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        // Instantiate the initial view controller
        guard let initialViewController = storyboard.instantiateInitialViewController() else {
            fatalError("Main storyboard has no initial view controller.")
        }

        // Set as root
        window.rootViewController = initialViewController

        // Keep reference
        self.window = window

        // Show window
        window.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
    }
}


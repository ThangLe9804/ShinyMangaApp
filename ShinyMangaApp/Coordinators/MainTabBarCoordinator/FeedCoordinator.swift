//
//  FeedCoordinator.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 2/7/25.
//

import UIKit
import SwiftUI

@MainActor
final class FeedCoordinator: @MainActor Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        let browseView = PlaceholderView(title: "Feed placeholder")
        let browseHostingController = UIHostingController(rootView: browseView)
        navigationController.pushViewController(browseHostingController, animated: true)
    }
}

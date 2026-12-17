//
//  MainCoordinator.swift
//  ShinyMangaApp
//
//  Created by Thang Le on 23/6/25.
//

import UIKit

@MainActor
final class MainCoordinator {
  var childCoordinators: [Coordinator] = []
  var tabBarController: UITabBarController

  init(tabBarController: UITabBarController) {
    self.tabBarController = tabBarController
  }

  func start() {
    let browseCoordinator = self.getBrowseCoordinator()
    self.childCoordinators.append(browseCoordinator)

    let feedCoordinator = self.getFeedCoordinator()
    self.childCoordinators.append(feedCoordinator)

    let libraryCoordinator = self.getLibraryCoordinator()
    self.childCoordinators.append(libraryCoordinator)

    self.tabBarController.viewControllers = [
      browseCoordinator.navigationController,
      feedCoordinator.navigationController,
      libraryCoordinator.navigationController,
    ]
  }

  func getLibraryCoordinator() -> Coordinator {
    let libraryCoordinator = LibraryCoordinator(navigationController: UINavigationController())
    libraryCoordinator.start()
    libraryCoordinator.navigationController.tabBarItem = UITabBarItem(
      title: "About",
      image: UIImage(systemName: "person.circle"),
      selectedImage: UIImage(systemName: "person.circle.fill")
    )
    return libraryCoordinator
  }

  func getFeedCoordinator() -> Coordinator {
    let feedCoordinator = FeedCoordinator(navigationController: UINavigationController())
    feedCoordinator.navigationController.tabBarItem = UITabBarItem(
      title: "Search",
      image: UIImage(systemName: "magnifyingglass.circle"),
      selectedImage: UIImage(systemName: "magnifyingglass.circle.fill")
    )
    feedCoordinator.start()
    return feedCoordinator
  }

  func getBrowseCoordinator() -> Coordinator {
    let browseCoordinator = BrowseCoordinator(navigationController: UINavigationController())
    browseCoordinator.navigationController.tabBarItem = UITabBarItem(
      title: "Home",
      image: UIImage(systemName: "house.circle"),
      selectedImage: UIImage(systemName: "house.circle.fill")
    )
    browseCoordinator.start()
    return browseCoordinator
  }
}

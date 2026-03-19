//
//  SportsViewController.swift
//
//
//  Created by Monika Stoyanova on 17.03.26.
//

import UIKit

@MainActor
final class SportsCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    let navigationController: UINavigationController

    private var loadTask: Task<Void, Never>?
    private let favoritesService: FavoritesServiceProtocol
    private let sportsService: SportsServiceProtocol
    private var viewModel: SportsViewModelProtocol

    // MARK: - Init
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        self.navigationController.isNavigationBarHidden = false
        self.navigationController.navigationBar.prefersLargeTitles = true
        self.favoritesService = FavoritesService()
        self.sportsService = SportsService()
        self.viewModel = SportsViewModel(favoritesService: favoritesService, sportsService: sportsService)
    }

    func start() {
        let viewController = SportsViewController(viewModel: viewModel)
        viewModel.onError = { [weak self] message in
            self?.presentAlert(with: message)
        }
        
        navigationController.setViewControllers([viewController], animated: false)
        
        loadTask = Task {
            await self.viewModel.load()
        }
    }
    
    // MARK: - Private
    
    private func presentAlert(with message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in
            Task {
                await self.viewModel.load()
            }
        })
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        navigationController.visibleViewController?.present(alert, animated: true)
    }
}

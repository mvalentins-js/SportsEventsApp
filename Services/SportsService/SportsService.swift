//
//  SportsService.swift
//  SportsEventsApp
//
//  Created by Monika Stoyanova on 19.03.26.
//

protocol SportsServiceProtocol {
    func fetchSports() async throws -> [Sport]
}

final class SportsService: SportsServiceProtocol {
    
    private let urlString = "https://ios-kaizen.github.io/MockSports/sports.json"
    private let networkManager: NetworkManagerProtocol
    
    // MARK: - Init
    init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }
    
    func fetchSports() async throws -> [Sport] {
        try await networkManager.fetch([Sport].self, from: urlString)
    }
}

//
//  MockSportsService.swift
//  SportsEventsApp
//
//  Created by Monika Stoyanova on 19.03.26.
//

@testable import SportsEventsApp

final class MockSportsService: SportsServiceProtocol {
    var result: Result<[Sport], Error> = .success([])
    var fetchCallCount = 0

    func fetchSports() async throws -> [Sport] {
        fetchCallCount += 1
        switch result {
        case .success(let sports): return sports
        case .failure(let error): throw error
        }
    }
}

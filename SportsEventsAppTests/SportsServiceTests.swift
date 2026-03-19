//
//  SportsServiceTests.swift
//  SportsEventsAppTests
//
//  Created by Monika Stoyanova on 19.03.26.
//

import XCTest
@testable import SportsEventsApp

// MARK: - Mock

final class MockNetworkManager: NetworkManagerProtocol {
    var result: Result<Any, Error> = .success([])
    var fetchCallCount = 0
    
    func fetch<T: Decodable>(_ type: T.Type, from urlString: String) async throws -> T {
        fetchCallCount += 1
        switch result {
        case .success(let value):
            guard let typedValue = value as? T else {
                throw APIError.decodingFailed
            }
            return typedValue
        case .failure(let error):
            throw error
        }
    }
}

// MARK: - Tests

final class SportsServiceTests: XCTestCase {
    
    private var sut: SportsService!
    private var mockNetworkManager: MockNetworkManager!
    
    override func setUp() {
        super.setUp()
        mockNetworkManager = MockNetworkManager()
        sut = SportsService(networkManager: mockNetworkManager)
    }
    
    override func tearDown() {
        sut = nil
        mockNetworkManager = nil
        super.tearDown()
    }
    
    // MARK: - Tests
    
    func test_fetchSports_success_returnsExpectedSports() async throws {
        let expectedSports = [
            Sport(id: "FOOT", name: "Football", events: []),
            Sport(id: "BASK", name: "Basketball", events: [])
        ]
        mockNetworkManager.result = .success(expectedSports)
        
        let result = try await sut.fetchSports()
        
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].id, "FOOT")
        XCTAssertEqual(result[1].id, "BASK")
    }
    
    func test_fetchSports_callsNetworkManagerOnce() async throws {
        mockNetworkManager.result = .success([Sport]())
        
        _ = try await sut.fetchSports()
        
        XCTAssertEqual(mockNetworkManager.fetchCallCount, 1)
    }
    
    func test_fetchSports_requestFailed_throwsError() async {
        mockNetworkManager.result = .failure(APIError.requestFailed)
        
        do {
            _ = try await sut.fetchSports()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertEqual(error as? APIError, APIError.requestFailed)
        }
    }
    
    func test_fetchSports_invalidURL_throwsError() async {
        mockNetworkManager.result = .failure(APIError.invalidURL)
        
        do {
            _ = try await sut.fetchSports()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertEqual(error as? APIError, APIError.invalidURL)
        }
    }
    
    func test_fetchSports_decodingFailed_throwsError() async {
        mockNetworkManager.result = .failure(APIError.decodingFailed)
        
        do {
            _ = try await sut.fetchSports()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertEqual(error as? APIError, APIError.decodingFailed)
        }
    }
    
    func test_fetchSports_success_returnsEmptyArray() async throws {
        mockNetworkManager.result = .success([Sport]())
        
        let result = try await sut.fetchSports()
        
        XCTAssertTrue(result.isEmpty)
    }
    
}

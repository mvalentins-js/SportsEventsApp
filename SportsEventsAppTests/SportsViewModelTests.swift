//
//  Untitled.swift
//  SportsEventsApp
//
//  Created by Monika Stoyanova on 19.03.26.
//

import XCTest
@testable import SportsEventsApp

// MARK: - Helpers

extension Sport {
    static func mock(id: String = "FOOT",
                     name: String = "Football",
                     events: [Event] = []) -> Sport {
        Sport(id: id, name: name, events: events)
    }
}

extension Event {
    static func mock(id: String = "event1",
                     sportId: String = "FOOT",
                     name: String = "TeamA-TeamB",
                     timestamp: TimeInterval = Date().timeIntervalSince1970 + 3600) -> Event {
        Event(id: id, sportId: sportId, name: name, timestamp: timestamp)
    }
}

// MARK: - Tests

@MainActor
final class SportsViewModelTests: XCTestCase {

    private var sut: SportsViewModel!
    private var mockSportsService: MockSportsService!
    private var mockFavoritesService: MockFavoritesService!

    override func setUp() {
        super.setUp()
        mockSportsService = MockSportsService()
        mockFavoritesService = MockFavoritesService()
        sut = SportsViewModel(favoritesService: mockFavoritesService,
                              sportsService: mockSportsService)
    }

    override func tearDown() {
        sut = nil
        mockSportsService = nil
        mockFavoritesService = nil
        super.tearDown()
    }

    // MARK: - load

    func test_load_emitsLoadingStateThenLoadedState() async {
        mockSportsService.result = .success([Sport.mock()])
        
        let loadingExpectation = expectation(description: "loading state")
        let loadedExpectation = expectation(description: "loaded state")
        
        sut.onStateChanged = { state in
            switch state {
            case .loading: loadingExpectation.fulfill()
            case .loaded: loadedExpectation.fulfill()
            case .error: XCTFail("Unexpected error state")
            }
        }
        
        await sut.load()
        
        await fulfillment(of: [loadingExpectation, loadedExpectation], timeout: 1.0)
    }

    func test_load_success_populatesSections() async {
        let sports = [
            Sport.mock(id: "FOOT", name: "Football", events: [.mock(id: "e1")]),
            Sport.mock(id: "BASK", name: "Basketball", events: [.mock(id: "e2")])
        ]
        mockSportsService.result = .success(sports)

        let loadedExpectation = expectation(description: "loaded state")
        sut.onStateChanged = { state in
            if state == .loaded { loadedExpectation.fulfill() }
        }

        await sut.load()
        await fulfillment(of: [loadedExpectation], timeout: 1.0)

        XCTAssertEqual(sut.sections.count, 2)
        XCTAssertEqual(sut.sections[0].title, "Football")
        XCTAssertEqual(sut.sections[1].title, "Basketball")
    }

    func test_load_success_emptyArray_sectionsIsEmpty() async {
        mockSportsService.result = .success([])

        let loadingExpectation = expectation(description: "loading state")
        let loadedExpectation = expectation(description: "loaded state")
        
        sut.onStateChanged = { state in
            switch state {
            case .loading: loadingExpectation.fulfill()
            case .loaded: loadedExpectation.fulfill()
            case .error: XCTFail("Unexpected error state")
            }
        }

        await sut.load()

        XCTAssertTrue(sut.sections.isEmpty)
        await fulfillment(of: [loadingExpectation, loadedExpectation], timeout: 1.0)
    }

    func test_load_failure_emitsErrorState() async {
        mockSportsService.result = .failure(APIError.requestFailed)

        let errorExpectation = expectation(description: "error state")
        
        sut.onStateChanged = { state in
            if state == .error {
                errorExpectation.fulfill()
            }
        }

        await sut.load()

        await fulfillment(of:[errorExpectation], timeout: 1.0)
    }

    func test_load_failure_callsOnError() async {
        mockSportsService.result = .failure(APIError.requestFailed)
        
        let errorExpectation = expectation(description: "error state")
        
        sut.onError = { _ in errorExpectation.fulfill() }

        await sut.load()

        await fulfillment(of:[errorExpectation], timeout: 1.0)
    }

    func test_load_failure_sectionsRemainsEmpty() async {
        mockSportsService.result = .failure(APIError.requestFailed)

        await sut.load()

        XCTAssertTrue(sut.sections.isEmpty)
    }

    // MARK: - toggleExpand

    func test_toggleExpand_collapsesExpandedSection() async {
        await loadAndWait(sports: [Sport.mock()])
        sut.toggleExpand(index: 0)
        XCTAssertFalse(sut.sections[0].isExpanded)
    }

    func test_toggleExpand_expandsCollapsedSection() async {
        await loadAndWait(sports: [Sport.mock()])
        sut.toggleExpand(index: 0)
        sut.toggleExpand(index: 0)
        XCTAssertTrue(sut.sections[0].isExpanded)
    }

    func test_toggleExpand_callsOnSectionUpdated() async {
        await loadAndWait(sports: [Sport.mock()])
        var updatedIndex: Int?
        sut.onSectionUpdated = { updatedIndex = $0 }
        sut.toggleExpand(index: 0)
        XCTAssertEqual(updatedIndex, 0)
    }

    // MARK: - toggleFavorite

    func test_toggleFavorite_marksFavorite() async {
        await loadAndWait(sports: [Sport.mock(events: [.mock(id: "e1")])])
        await sut.toggleFavorite(eventId: "e1", at: 0)
        XCTAssertTrue(sut.sections[0].events[0].isFavorite)
    }

    func test_toggleFavorite_unmarksFavorite() async {
        await loadAndWait(sports: [Sport.mock(events: [.mock(id: "e1")])])
        await sut.toggleFavorite(eventId: "e1", at: 0)
        await sut.toggleFavorite(eventId: "e1", at: 0)
        XCTAssertFalse(sut.sections[0].events[0].isFavorite)
    }

    func test_toggleFavorite_favoritedEventSortedFirst() async {
        let events = [Event.mock(id: "e1"), Event.mock(id: "e2"), Event.mock(id: "e3")]
        await loadAndWait(sports: [Sport.mock(events: events)])
        await sut.toggleFavorite(eventId: "e2", at: 0)
        XCTAssertEqual(sut.sections[0].events[0].id, "e2")
    }

    func test_toggleFavorite_callsOnFavouritesUpdated() async {
        await loadAndWait(sports: [Sport.mock(events: [.mock(id: "e1")])])

        var updatedRow: Int?
        sut.onFavouritesUpdated = { updatedRow = $0 }

        await sut.toggleFavorite(eventId: "e1", at: 0)

        XCTAssertEqual(updatedRow, 0)
    }

    // MARK: - isFavorite

    func test_isFavorite_returnsFalseByDefault() {
        XCTAssertFalse(sut.isFavorite(eventId: "e1"))
    }

    func test_isFavorite_returnsTrueAfterToggle() {
        mockFavoritesService.favoriteIds.insert("e1")
        XCTAssertTrue(sut.isFavorite(eventId: "e1"))
    }
    
    // MARK: - Private
    
    private func loadAndWait(sports: [Sport]) async {
        mockSportsService.result = .success(sports)
        let loadedExpectation = expectation(description: "loaded state")
        sut.onStateChanged = { state in
            if state == .loaded { loadedExpectation.fulfill() }
        }
        await sut.load()
        await fulfillment(of: [loadedExpectation], timeout: 1.0)
    }
    
}

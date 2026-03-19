//
//  Untitled.swift
//  SportsEventsApp
//
//  Created by Monika Stoyanova on 19.03.26.
//

import XCTest
@testable import SportsEventsApp

final class FavoritesServiceTests: XCTestCase {
    
    private var sut: FavoritesServiceProtocol!
    
    override func setUp() {
        super.setUp()
        sut = MockFavoritesService()
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // MARK: - isFavorite
    
    func test_isFavorite_whenEventNotAdded_returnsFalse() {
        XCTAssertFalse(sut.isFavorite(eventId: "event1"))
    }
    
    func test_isFavorite_whenEventAdded_returnsTrue() async {
        await sut.toggleFavorite(eventId: "event1")
        XCTAssertTrue(sut.isFavorite(eventId: "event1"))
    }
    
    func test_isFavorite_afterToggleTwice_returnsFalse() async {
        await sut.toggleFavorite(eventId: "event1")
        await sut.toggleFavorite(eventId: "event1")
        XCTAssertFalse(sut.isFavorite(eventId: "event1"))
    }
    
    func test_toggleFavorite_multipleDifferentEvents() async {
        await sut.toggleFavorite(eventId: "event1")
        await sut.toggleFavorite(eventId: "event2")
        XCTAssertTrue(sut.isFavorite(eventId: "event1"))
        XCTAssertTrue(sut.isFavorite(eventId: "event2"))
    }
    
    func test_toggleFavorite_removingOneDoesNotAffectOthers() async {
        await sut.toggleFavorite(eventId: "event1")
        await sut.toggleFavorite(eventId: "event2")
        await sut.toggleFavorite(eventId: "event1")
        XCTAssertFalse(sut.isFavorite(eventId: "event1"))
        XCTAssertTrue(sut.isFavorite(eventId: "event2"))
    }
    
}

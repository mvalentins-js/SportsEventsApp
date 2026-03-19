//
//  MockFavoritesService.swift
//  SportsEventsApp
//
//  Created by Monika Stoyanova on 19.03.26.
//

@testable import SportsEventsApp

final class MockFavoritesService: FavoritesServiceProtocol {
    var favoriteIds: Set<String> = []
    var toggleCallCount = 0

    func isFavorite(eventId: String) -> Bool {
        favoriteIds.contains(eventId)
    }

    func toggleFavorite(eventId: String) async {
        toggleCallCount += 1
        if favoriteIds.contains(eventId) {
            favoriteIds.remove(eventId)
        } else {
            favoriteIds.insert(eventId)
        }
    }
}

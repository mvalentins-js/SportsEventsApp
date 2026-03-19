//
//  FavoritesService.swift
//
//
//  Created by Monika Stoyanova on 17.03.26.
//

import Foundation

protocol FavoritesServiceProtocol: AnyObject {
    func isFavorite(eventId: String) -> Bool
    func toggleFavorite(eventId: String) async
}

final class FavoritesService: FavoritesServiceProtocol {

    private var favoriteIds: Set<String> = []

    var favoritesDidUpdate: (() -> Void)?

    func isFavorite(eventId: String) -> Bool {
        favoriteIds.contains(eventId)
    }

    func toggleFavorite(eventId: String) async {
        if favoriteIds.contains(eventId) {
            favoriteIds.remove(eventId)
        } else {
            favoriteIds.insert(eventId)
        }
    }
}

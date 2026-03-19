//
//  SportsViewModel.swift
//
//
//  Created by Monika Stoyanova on 17.03.26.
//

import Foundation

enum ViewState {
    case loading
    case loaded
    case error
}

@MainActor
protocol SportsViewModelProtocol: AnyObject {
    var sections: [SportCellViewModel] { get }
    var onStateChanged: ((ViewState) -> Void)? { get set }
    var onSectionUpdated: ((Int) -> Void)? { get set }
    var onFavouritesUpdated: ((Int) -> Void)? { get set }
    var onCountdownTick: (() -> Void)? { get set }
    var onError: ((String) -> Void)? { get set }
    
    func toggleExpand(index: Int)
    func toggleFavorite(eventId: String, at row: Int) async
    func isFavorite(eventId: String) -> Bool
    func countdownString(for event: Event) -> String
    func load() async
}

@MainActor
final class SportsViewModel: SportsViewModelProtocol {
    
    var onSectionUpdated: ((Int) -> Void)?
    var onFavouritesUpdated: ((Int) -> Void)?
    var onStateChanged: ((ViewState) -> Void)?
    var onCountdownTick: (() -> Void)?
    var onError: ((String) -> Void)?

    private(set) var sections: [SportCellViewModel] = []
    private let favoritesService: FavoritesServiceProtocol
    private let sportsService: SportsServiceProtocol
    private var loadTask: Task<Void, Never>?
    private var countdownTimer: Timer?

    // MARK: - Init
    
    init(favoritesService: FavoritesServiceProtocol,
         sportsService: SportsServiceProtocol) {
        self.favoritesService = favoritesService
        self.sportsService = sportsService
    }
    
    deinit {
        loadTask?.cancel()
        countdownTimer?.invalidate()
    }
    
    func load() async {
        loadTask = Task { @MainActor in
            await loadSports()
        }
    }
    
    func toggleExpand(index: Int) {
        guard index >= 0, index < sections.count else { return }
        var newSections = sections
        let current = newSections[index]
        newSections[index] = SportCellViewModel(title: current.title,
                                                isExpanded: !current.isExpanded,
                                                events: current.events)
        sections = newSections
        
        self.onSectionUpdated?(index)
    }

    func toggleFavorite(eventId: String, at row: Int) async {
        await favoritesService.toggleFavorite(eventId: eventId)
        handleFavoritesUpdated(at: row)
    }

    func isFavorite(eventId: String) -> Bool {
        favoritesService.isFavorite(eventId: eventId)
    }

    func countdownString(for event: Event) -> String {
        event.startDate.countdownString
    }
    
    // MARK: - Private
    
    @MainActor
    private func loadSports() async {
        onStateChanged?(.loading)
            do {
                let result = try await self.sportsService.fetchSports()
                self.sections = result.map { sport in
                            SportCellViewModel(
                                title: sport.name,
                                isExpanded: true,
                                events: sport.events.map { event in
                                    EventCellViewModel(
                                        id: event.id,
                                        title: event.sportId,
                                        subtitle: event.name,
                                        isFavorite: favoritesService.isFavorite(eventId: event.id),
                                        eventDate: Date(timeIntervalSince1970: event.timestamp)
                                    )
                                })
                        }
                self.onStateChanged?(.loaded)
                self.startCountdownTimer()
                
            } catch {
                onError?("Failed to load sports. Please try again.")
                onStateChanged?(.error)
            }
    }
    
    private func handleFavoritesUpdated(at row: Int) {
    
        for sectionIndex in sections.indices {
            
            for eventIndex in sections[sectionIndex].events.indices {
                let eventId = sections[sectionIndex].events[eventIndex].id
                
                sections[sectionIndex].events[eventIndex].isFavorite =
                favoritesService.isFavorite(eventId: eventId)
            }
            
            sections[sectionIndex].events.sort {
                $0.isFavorite && !$1.isFavorite
            }
        }
        onFavouritesUpdated?(row)
    }
    
    private func startCountdownTimer() {
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.onCountdownTick?()
            }
        }
    }
    
}

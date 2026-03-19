# SportsEventsApp

UITableView → SportCell → UICollectionView (horizontal) → EventCell, using **MVVM-C**.

## Structure

- **Core/Models** – `Sport`, `Event`
- **Core/Utilities** – `Date+Countdown`, `SampleData`
- **Core/Coordination** – `Coordinator` protocol
- **Features/Sports** – Sports screen
  - **Coordinator** – `SportsCoordinator` (creates VM & VC, injects dependencies)
  - **ViewModel** – `SportsViewModel` (sections, expand/collapse, favorites)
  - **ViewController** – `SportsViewController` (UITableView)
  - **Cells/SportCell** – Row with header + horizontal `UICollectionView`
  - **Cells/EventCell** – Title, subtitle, countdown, star (favorite)
- **Services/FavoritesService** – In-memory favorites (protocol + implementation)
- **App** – `AppDelegate` (window, nav, coordinator start)

## Flow

1. `AppDelegate` creates `UINavigationController`, `FavoritesService`, `SportsCoordinator`, then calls `coordinator.start()`.
2. `SportsCoordinator` creates `SportsViewModel` (with `FavoritesService` and sample sports) and `SportsViewController`, then sets the VC as the root of the navigation controller.
3. `SportsViewController` shows a `UITableView`; each row is a `SportCell`.
4. `SportCell` shows a tappable header (sport name + chevron) and a horizontal `UICollectionView` of `EventCell` when expanded.
5. `EventCell` shows title, subtitle, countdown, and a star button; star toggles favorite via `FavoritesService` and the ViewModel updates the list.

## Running in Xcode

1. Open **`SportsEventsApp.xcodeproj`** in Xcode (double-click or File → Open).
2. Select a simulator or device, then press **⌘R** to build and run.
3. The app shows sample sports (Football, Basketball, Tennis) with events; tap a sport header to expand/collapse, tap the star on an event to favorite it.

## Expand / collapse

Tap the sport row header (name + chevron) to expand or collapse the horizontal list of events for that sport.

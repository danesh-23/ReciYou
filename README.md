# 🍽️ ReciYou

A Swift 6-powered recipe browsing and social feed application built with clean architecture principles, strict concurrency, modular design, and a focus on production-quality engineering practices. I've completed the initial requirements of a displaying a collection of recipes and including some filtering and debouncing. In addition to this, I've also implemented a recipe feed just as another view to demonstrate some navigation as well as handling some real  somewhat usecases the business might be moving towards(based on last convo). Unit testing has also been included as a part of this work for the recipes list due to time constraints.

---

## 🚀 Getting Started

1. Clone the project
2. Ensure **Swift 6** strict concurrency is enabled (already configured in the project)
3. Build and run on iOS Simulator or device
4. Run all tests via **Product → Test** or `⌘U`

> The app defaults to the JSON-backed repository for all data, requiring no API keys or external services to run.

---

## 🈴 Evaluation

Before getting into the separate sections, thought I'd quickly address some of the evaluation points.
| Point | Explanation |
|---|---|
| Logical and intuitive user experience | Displays the items in a grid of 2 views not constraining views and top-aligned for a clean look. Filters placed in the toolbar as this is typically where users expect a filter button to be. Searching extends to titles and ingredients and was selectively chosen in place of servings/instructions etc as the results returned might not be expected if users matched normal words that would be present in instructions. Dietary type could have also been added. Finally, recipes feed has an infinite style pagination system where it detects when the user is 3 items from the end and starts loading so the user should ideally never encounter the end and proper loading view is shown if they do reach the end before the next batch loads. |
| Use of frameworks and leveraging SwiftUI idioms | Fully native SwiftUI used using Observable instead of Combine's Published. Image loading is also done using built-in AsyncImage. External libraries were considered for skeleton loading to have a prettier loading interface but was shelved due to time constraints. |
| Naming conventions | Typically use camel case as is convention for Swift. Also, I prefer having views suffixed with View to make it clear and ViewModels to be suffixed with ViewModels and referencing instances of it within should just be viewModel. |
| Documentation of any assumptions or unclear boundaries | Many assumptions were made and to highlight a few; the endpoints, API layers, repository layer in terms of how remote apis would be accessed etc. To be fair, most of it is wrt to mocking what connecting to the backend would be like as the main goal of this project is quite direct in that it is viewing a list of items and being able to search/filter them. |
| Handling of errors and/or constraints were needed | Errors are quite detailed handled in each layer so repository and API as well as separate error views within the presentation layer such as `FeedErrorView` and `errorPlaceholder` in `RecipeCardView`. There were many features/capabilities that were foregone simply due to time constraints and I outline them throughout the Readme but a couple are more unit tests, ui tests, a sort button that would go well with filter, the classic deeplinking(which is pretty crucial to any app and also quite fun to build), more previews support for views, adding some sort of fetch more mechanism for the recipes list similar to feeds. |

---

## ✅ Features Implemented

### Recipe List
- Browse a scrollable, searchable list of recipes
- Filter by dietary attributes (vegan, vegetarian, gluten-free, etc.)
- Filter by servings range and included/excluded ingredients
- Search with 300ms debounce to prevent excessive filtering during typing
- Active filter count badge on the filter panel
- Clear all filters in one tap, restoring the full recipe list
- Error state with retry capability

### Recipe Feed
- Infinite-scrolling social feed of recipe posts
- Pagination — loads 5 posts initially, fetches the next page when within 3 posts of the bottom
- Pull-to-refresh support
- Post cards showing author avatar, verified badge, recipe chip, likes, comments, and hashtags
- Author and recipe tap-through navigation hooks

---

## 🏗️ Architecture

I've structured the app with **Clean Architecture** principles; separated into three explicit layers - Domain, Data and Presentation layers. The architecture is consistent across both features (Recipe List and Recipe Feed) so that patterns are immediately recognisable by any future devs joining(hypothetically).

```
ReciYou/
├── Domain/          ← Models, repository protocols, business logic
├── Data/            ← Repository implementations, API, DTOs, JSON fixtures
└── Presentation/    ← ViewModels, Views, Navigation services, Coordinators
```

### 1. Domain Layer

Contains the core models, repository protocol definitions, and any business logic that is independent of how data is fetched or presented.

**Models** are value types (`struct`) wherever possible, conforming to `Identifiable`, `Equatable`, `Hashable`, and `Sendable`. `Sendable` conformance is a non-negotiable given Swift 6 strict concurrency — all domain models must be safe to pass across actor boundaries without copying.

**Repository protocols** define the data contract; rest of the app follows these abstractions, never against concrete implementations. This means the presentation layer doesn't know or care whether data comes from a JSON file, a remote API, or a mock — and switching between them requires changing exactly one line.

**Example domain contract:**
```swift
protocol FeedRepository: Sendable {
    func fetchFeed(count: Int) async throws -> [FeedPost]
    func fetchNextPage(count: Int, after postID: String) async throws -> [FeedPost]
}
```

### 2. Data Layer

Provides concrete implementations of the domain protocols. Each feature area ships three repository implementations:

| Implementation | Purpose |
|---|---|
| `JSONRecipesListRepository` / `JSONFeedRepository` | Reads from a bundled `.json` file. Used during development and as the app default. |
| `RemoteRecipesListRepository` / `RemoteFeedRepository` | Connects to the real API via the generic `API` protocol. Swapped in for production by changing one line in the coordinator. |
| `MockRecipesListRepository` | In-memory, configurable for tests however not created mocks for feed due to time constraints. Supports failure simulation and delay simulation. |

The remote implementations are **generic over the `API` protocol**:
```swift
final class RemoteFeedRepository<Remote: API>: FeedRepository
    where Remote.Endpoint == RecipesFeedEndpoint { ... }
```

This pattern means the networking implementation is fully injectable and can handle fully dynamic endpoints without changing anything else. In tests, a mock `API` conformance replaces the real `APIImpl` without any structural change to the repository.

**DTOs** (Data Transfer Objects) sit exclusively in the data layer and are mapped to domain models at the repository boundary via `toDomain()` extensions. This insulates the domain and presentation layers from API shape changes — if the backend renames a field, only the DTO `CodingKeys` changes, nothing else.

**Error types** are feature-scoped (`RepositoryError`, `FeedRepositoryError`) and conform to `LocalizedError` so that error descriptions propagate cleanly all the way to the UI without requiring special handling at each layer.

### 3. Presentation Layer

Each screen consists of four collaborating components:

| Component | Responsibility |
|---|---|
| `ViewModel` | Owns state, coordinates repository calls, applies business rules for UI |
| `View` | Declarative rendering driven entirely by ViewModel state |
| `Navigation` | Wraps the coordinator and exposes typed navigation actions |
| `Coordinator` | UIKit-level controller of the navigation stack |

**State is modelled as an enum**, not as a collection of boolean flags:

```swift
enum RecipeFeedState: Equatable {
    case idle
    case loading
    case loaded([FeedPost])
    case loadingMore([FeedPost]) // carries existing posts, no flicker
    case error(String)
}
```

This approach makes impossible states impossible. You cannot simultaneously be `loading` and `loaded`, which a pair of `isLoading: Bool` and `recipes: [Recipe]` would allow. The `loadingMore` case is particularly important — it carries the current posts as an associated value so the feed never blanks out during pagination.

---

## 💡 Key Technical Decisions

| Decision | Rationale |
|---|---|
| Swift 6 strict concurrency throughout | With `SWIFT_STRICT_CONCURRENCY = complete`, data races become compile-time errors rather than runtime crashes and ensures safe UI updates and all calls to async methods (e.g. repository) are wrapped safely with await, and Task is used explicitly to prevent suspension or cancellation issues in view logic. All ViewModels are `@MainActor` isolated, all domain models and repository protocols are `Sendable`, and all async boundaries are explicit. Building Swift 6-first from the start is significantly easier than retrofitting it later into a codebase that grew without concurrency. |
| `@Observable` over `ObservableObject` | `@Observable` (introduced in iOS 17) removes the need for `@Published` annotations on every property and eliminates the unnecessary view re-renders that `ObservableObject` causes. Views only re-render when a property they actually access changes, making the rendering model more precise. |
| Protocol-first repository design | Every data-fetching interface is defined as a protocol before any implementation is written. This enforces the Dependency Inversion Principle (SOLID) and means the ViewModel, being initialised with a protocol type, never has a compile-time dependency on any concrete data source. Swapping JSON for remote for mock is a one-line coordinator change. |
| State enum over boolean flags | Modelling screen state as a discriminated union prevents impossible states at the type level. This is especially valuable for pagination, where the difference between "loading the first page" and "loading more pages into existing content" are pretyy important and should be structurally distinct, not inferred from combinations of flags. |
| Generic remote repositories | `RemoteFeedRepository<Remote: API>` has a constraint `where Remote.Endpoint == FeedEndpoint` which ensures at compile time that you cannot accidentally pass the wrong endpoint type to the wrong repository. It also keeps the repository fully testable by injecting a mock `API` conformance without needing a real network layer. |
| DTO → Domain mapping at the repository boundary | API response shapes (DTOs) are kept entirely within the data layer. The moment data crosses the repository boundary it becomes a domain model. This means a backend schema change - renaming a field, changing a date format - is contained to a single file (the DTO and its `CodingKeys`) and has zero damage into the domain or presentation layers. |
| Coordinator pattern for navigation | Navigation logic lives in coordinators, not in views. Views have zero knowledge of what screen comes next — they invoke typed callbacks on a navigation service protocol. This means views are reusable (the recipe detail could be reached from the list, the feed, or a deep link), and the full navigation graph is visible in one place per feature. `RecipeFeedNavigation` and `RecipesListNavigation` both inherit from `BaseNavigation`, keeping common actions (`goBack`, `dismiss`, `switchToTab`) in one place while feature-specific actions are additive. |
| Pagination via cursor pattern | Feed pagination uses the ID of the last loaded post as a cursor rather than a page number. This mirrors how I'm assuming the current ReciMe API pagination works and avoids the page drift problem inherent to offset-based pagination. The `loadMoreIfNeeded(for:)` method checks whether the visible post is within 3 of the end, triggering the next fetch with zero coupling to the scroll implementation. |
| Debounced search | `performSearch()` cancels any in-flight search task and waits 300ms before executing. Calling `updateSearchQuery(_:)` rapidly (as a user types) therefore results in exactly one repository call for the final query rather than one per every letter typed. The cancellation is handled by Swift structured concurrency — `searchTask?.cancel()` and checking `Task.isCancelled` - rather than any third-party reactive framework. |
| SwiftUI previews | Most views have multiple `#Preview` macros covering different states. This is possible because all data dependencies are injected through the ViewModel constructor and the ViewModel accepts any `FeedRepository` / `RecipesListRepository` conformance. |
| Separation of `FeedRecipeSummary` from `Recipe` | A post in the feed only needs a handful of recipe fields — title, thumbnail, time, difficulty, dietary attributes. Using the full `Recipe` model would couple the feed feature to the recipe list feature at the model layer, meaning changes to `Recipe` could unintentionally break feed.

---

## 🌐 API Layer

The networking layer is built around the `API` protocol and an `EndpointType` protocol, making it trivially extensible to new features:

```swift
// Adding a new feature endpoint requires implementing one enum
enum FeedEndpoint {
    case feed(count: Int)
    case feedPage(count: Int, after: String)
}

extension FeedEndpoint: EndpointType {
    var path: String { ... }
    var method: HTTPMethod { ... }
    var queryItems: [URLQueryItem]? { ... }
}

// The generic repository picks it up automatically
RemoteFeedRepository<APIImpl<FeedEndpoint>>()
```

Adding a new endpoint to an existing feature is an additive change — no existing code is modified. This fulfils the Open/Closed Principle: open for extension, closed for modification.

---

## 🧪 Testing Strategy

Tests are written with the **Swift Testing** framework throughout. XCTest is not used.

### Why Swift Testing over XCTest

| Feature | XCTest | Swift Testing |
|---|---|---|
| Test organisation | Inheritance-based classes | `@Suite` struct grouping |
| Assertions | Many specialised functions | Unified `#expect()` |
| Parameterised tests | Manual loops | Native `arguments:` |
| Async | Expectation-based | Native `async/await` |
| Parallel execution | Opt-in | Default |

### Repository Tests (`RecipeListRepositoryTests`)

Tests are organised into named suites:
- `@Suite("JSON Repository")` — Core fetch and search contract

### ViewModel Tests (`RecipeListViewModelTests`)

ViewModel tests use two test doubles:

**`MockRecipesListRepository`** — Configurable for success, failure, delay, and call tracking. Mutable properties (`shouldFail`, `recipesToReturn`) allow a single instance to be reconfigured within a test, enabling the retry-after-error test pattern without creating new instances.

**`MockNavigationService`** — Captures navigation calls and the arguments passed to them, allowing navigation to be verified without actually pushing view controllers.

Tests are organised by concern:
- `@Suite("State Management")` — State transition correctness (idle → loading → loaded, error recovery)
- `@Suite("Search & Filtering")` — Debounce behaviour, rapid cancellation, filter clearing
- `@Suite("Navigation")` — Navigation service delegation

The debounce test uses real timing (`Task.sleep`) because debounce is a temporal behaviour — abstracting the clock would test the mock, not the code:
```swift
sut.updateSearchQuery("pasta")
#expect(!repository.searchRecipesCalled)   // Not immediate
try await Task.sleep(nanoseconds: 350_000_000)
#expect(repository.searchRecipesCalled)    // Fires after debounce period
```

### Test Fixtures

JSON test fixtures (`recipes-valid.json`, `recipes-empty.json`, `recipes-invalid.json`, `recipes-malformed.json`) live in the main target but have membership in both targets. They are loaded via `Bundle(for: Self.self)` — a class defined in the test target — which correctly resolves the test bundle without requiring `Bundle.module` (a SPM-only API).

## 🔧 Swapping Data Sources

The active repository is set in the coordinator's `start()` method. Swapping is a one-line change:

```swift
// In RecipeListCoordinator
func showRecipeList() {
    let repository: RecipesListRepository = JSONRecipesListRepository()   // development
    // let repository: RecipesListRepository = RemoteRecipesListRepository() // production
}

// In RecipeFeedCoordinator
func showRecipesFeed() {
    let repository: FeedRepository = JSONFeedRepository()                 // development
    // let repository: FeedRepository = RemoteFeedRepository()            // production
}
```

Both JSON repositories use the same DTO shape as the API response, so the `feed.json` and `recipes.json` fixtures are valid samples of what the real API would return.

---

## 🗂️ Feed Pagination Behaviour

The feed is designed to simulate realistic infinite scroll:

- **Initial load:** Fetches the first 5 posts from `feed.json` (25 total posts available)
- **Load-more trigger:** When a post within 3 of the last visible post appears on screen, `loadMoreIfNeeded(for:)` fires
- **State during pagination:** Transitions to `loadingMore([currentPosts])` — existing posts remain visible while the next page loads, preventing any content flicker
- **End of feed:** `JSONFeedRepository` throws `FeedRepositoryError.noMorePages` when no more content exists; the ViewModel absorbs this gracefully and sets `hasMorePages = false`
- **Concurrent protection:** `paginationTask` cancels any in-flight page load before starting a new one; a guard on `isLoadingMore` prevents duplicate requests

---

## 🧩 Features Not Yet Implemented

- Post detail screen
- Author profile screen
- Recipe detail screen
- Like / comment interactions
- Push notifications
- Offline caching (SwiftData integration)
- Localisation and internationalisation
- UI Testing (accessibility labels are in place, unlocking this when needed)
- Deep linking

---

## 🧾 Summary

ReciYou demonstrates full-stack Swift 6 engineering across two distinct features built on a shared architectural foundation. The repository pattern with three interchangeable implementations (JSON, remote, mock) provides a clean development experience, testable components, and a production-ready swap mechanism. State enum modelling, generic API types, cursor-based pagination, and protocol-first design collectively reflect the kind of architecture decisions that keep a codebase maintainable as it scales.

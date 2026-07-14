# SwiftUI Clean Architecture Template

A production-ready SwiftUI starter kit following Clean Architecture principles. Designed to be a reusable template for iOS apps with a strong focus on separation of concerns, testability, and maintainability.

## Architecture Overview

```
SwiftUICleanTemplate/
├── App/                        # App entry point & DI container
│   ├── SwiftUICleanTemplateApp.swift
│   ├── AppContainer.swift
│   └── ContentView.swift
│
├── Domain/                     # Business logic layer
│   ├── Entities/               # Core data types
│   ├── RepositoryInterfaces/   # Repository protocols
│   └── UseCases/               # Business operations
│
├── Data/                       # Data layer
│   ├── Network/                # API client & endpoint definitions
│   ├── Storage/                # Local persistence
│   └── Repositories/           # Repository implementations
│
├── Presentation/               # UI layer (MVVM)
│   ├── ViewModels/             # State & business logic for views
│   └── Views/
│       ├── Home/               # Feature-specific views
│       └── Reusable/           # Reusable UI components
│
├── Navigation/                 # Deeplink handling
│
SwiftUICleanTemplateTests/      # Unit tests
├── DomainTests/
├── PresentationTests/
└── MockRepositories.swift
```

## Architecture Layers

### Domain Layer
Holds all business logic and is completely independent of UIKit/SwiftUI and external frameworks.

- **Entities**: Simple data structures (`CounterValue`, `Note`)
- **Repository Interfaces**: Protocols defining data operations (e.g., `CounterRepositoryProtocol`, `NoteRepositoryProtocol`)
- **Use Cases**: Business operations that coordinate entities and repositories (`CounterUseCase`, `NoteUseCase`)

### Data Layer
Handles all data operations — both remote (API) and local (persistence).

- **Network**: `APIClient` (async/await-based), `Endpoint` protocol, `APIError` enum
- **Storage**: `KeyValueStoreProtocol` abstraction with `UserDefaultsStore` implementation
- **Repositories**: Concrete implementations of domain repository protocols

### Presentation Layer (MVVM)
All SwiftUI views and their corresponding ViewModels.

- **ViewModels**: `ObservableObject` classes marked with `@MainActor` that expose `@Published` state
- **Views**: Pure SwiftUI views that observe ViewModels
- **Reusable Components**: CardView, AppButton, ModalView, HeaderView, AppTable, SegmentedPickerView, CollapsiblePickerView

### App Layer
- **AppContainer**: Explicit dependency injection container (no external DI framework needed)
- **Entry Point**: Standard SwiftUI `@main` app lifecycle

### Navigation Layer
- **DeeplinkHandler**: Processes incoming URLs and routes them to the appropriate screen
- **Deeplink**: Type-safe enum representing navigable destinations

## Getting Started

### Option 1: XcodeGen (Recommended)

1. Install XcodeGen:
   ```bash
   brew install xcodegen
   ```

2. Generate the Xcode project:
   ```bash
   cd SwiftUICleanTemplate
   xcodegen generate
   ```

3. Open `SwiftUICleanTemplate.xcodeproj` and run the app.

### Option 2: Manual Xcode Setup

1. Create a new Xcode project: **File > New > Project** → **iOS > App** (SwiftUI interface)
2. Name the project `SwiftUICleanTemplate` (or update imports throughout)
3. Navigate to the project folder and delete the default files
4. Copy the `SwiftUICleanTemplate/` directory from this template into your project folder
5. Drag the `SwiftUICleanTemplate` folder into Xcode's file navigator
6. For tests: Create a unit test target named `SwiftUICleanTemplateTests`
7. Add the test files to the test target
8. Set the **Bundle Identifier** to `com.yourapp.SwiftUICleanTemplate`

### Option 3: Swift Package Manager

The included `Package.swift` allows building the domain and data layers as a library:

```bash
swift build
swift test
```

Note: SPM builds the domain/data layers as a library. The SwiftUI app target requires an Xcode project.

## Dependency Injection

The `AppContainer` is the central DI registry. It lazily creates all dependencies and provides factory methods for ViewModels:

```swift
let container = AppContainer()
let viewModel = container.makeHomeViewModel()
```

Views receive their ViewModel through initialization (not through the environment), keeping the dependency graph explicit and testable:

```swift
struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
}
```

The container is injected into the view hierarchy via `environmentObject`:

```swift
WindowGroup {
    ContentView()
        .environmentObject(appContainer)
}
```

## Adding New Features

### 1. Domain Layer
```swift
// Domain/Entities/Item.swift
struct Item: Identifiable {
    let id: UUID
    var name: String
}

// Domain/RepositoryInterfaces/ItemRepositoryProtocol.swift
protocol ItemRepositoryProtocol {
    func getAll() async throws -> [Item]
    func save(_ item: Item) async throws
}

// Domain/UseCases/ItemUseCase.swift
protocol ItemUseCaseProtocol {
    func getAll() async throws -> [Item]
    func create(name: String) async throws -> Item
}

final class ItemUseCase: ItemUseCaseProtocol {
    private let repository: ItemRepositoryProtocol
    init(repository: ItemRepositoryProtocol) { self.repository = repository }
    // ...
}
```

### 2. Data Layer
```swift
// Data/Repositories/ItemRepository.swift
final class ItemRepository: ItemRepositoryProtocol {
    private let store: KeyValueStoreProtocol
    // ...
}
```

Register in `AppContainer`:
```swift
lazy var itemRepository: ItemRepositoryProtocol = ItemRepository(store: userDefaultsStore)
lazy var itemUseCase: ItemUseCaseProtocol = ItemUseCase(repository: itemRepository)
```

### 3. Presentation Layer
```swift
final class ItemListViewModel: ObservableObject {
    private let itemUseCase: ItemUseCaseProtocol
    @Published var items: [Item] = []
    // ...
}

struct ItemListView: View {
    @StateObject private var viewModel: ItemListViewModel
    // ...
}
```

## Reusable UI Components

| Component | Description |
|-----------|-------------|
| `CardView` | Container with shadow and rounded corners |
| `AppButton` | Styled button with primary/secondary/ghost variants |
| `ModalView` | Bottom sheet modal overlay |
| `HeaderView` | Title + subtitle header |
| `AppTable` | Generic list with empty state and swipe-to-delete |
| `SegmentedPickerView` | Segmented control wrapper |
| `CollapsiblePickerView` | Expandable option picker |

## API Client Usage

```swift
// Define an endpoint
struct GetUserEndpoint: Endpoint {
    var path: String { "/v1/users/\(userId)" }
    var method: HTTPMethod { .get }
    var queryParameters: [String: String] { [:] }

    let userId: String
}

// Make a request
let client = APIClient()
let user: User = try await client.request(GetUserEndpoint(userId: "123"))
```

## API Error Handling

```swift
do {
    let result: User = try await apiClient.request(endpoint)
} catch let error as APIError {
    switch error {
    case .noInternet:
        // Show offline state
    case .serverError(let code, let message):
        // Log server error
    case .decodingFailed:
        // Handle malformed response
    default:
        // Generic error handling
    }
}
```

## Testing

The template includes XCTest unit tests covering domain use cases and view models.

### Test Structure

- **DomainTests**: Test use case logic with mock repositories
- **PresentationTests**: Test ViewModel state transitions and error handling

### Writing Tests

Domain tests use `MockNoteRepository` and `MockCounterRepository` — in-memory implementations that conform to the repository protocols:

```swift
func testIncrementIncreasesCount() async throws {
    let mockRepo = MockCounterRepository()
    let useCase = CounterUseCase(repository: mockRepo)

    let result = try await useCase.increment()
    XCTAssertEqual(result.value, 1)
}
```

ViewModel tests follow the same pattern, injecting mocks and verifying `@Published` state:

```swift
func testAddNote() async {
    viewModel.newNoteTitle = "Test Note"
    await viewModel.addNote()

    XCTAssertEqual(viewModel.notes.count, 1)
    XCTAssertEqual(viewModel.notes.first?.title, "Test Note")
}
```

## Linting

This template includes a `.swiftlint.yml` configuration file. Install SwiftLint:

```bash
brew install swiftlint
```

Xcode runs SwiftLint automatically on build. Run it manually:

```bash
swiftlint
```

## Future Enhancements

This template provides the foundation. Common additions for production apps:

- **Networking**: Add URLSession configuration, retry logic, request interceptors
- **Persistence**: Add CoreData or SwiftData providers alongside `KeyValueStoreProtocol`
- **Analytics**: Add an analytics protocol and event tracker
- **Feature Flags**: Add a feature flag service with remote configuration
- **CI/CD**: Add GitHub Actions workflows for build + test
- **Snapshot Tests**: Add SwiftSnapshotTesting for UI coverage
- **Localization**: Add `.strings` files with a localization service
- **Coordinator Pattern**: Extend navigation with a coordinator/router

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## License

This template is available for unrestricted use in any project.

import Foundation

final class AppContainer: ObservableObject {
    // MARK: - Storage

    lazy var userDefaultsStore: KeyValueStoreProtocol = UserDefaultsStore()

    // MARK: - API Client

    lazy var apiClient: APIClient = APIClient()

    // MARK: - Repositories

    lazy var counterRepository: CounterRepositoryProtocol = CounterRepository(store: userDefaultsStore)
    lazy var noteRepository: NoteRepositoryProtocol = NoteRepository(store: userDefaultsStore)

    // MARK: - Use Cases

    lazy var counterUseCase: CounterUseCaseProtocol = CounterUseCase(repository: counterRepository)
    lazy var noteUseCase: NoteUseCaseProtocol = NoteUseCase(repository: noteRepository)

    // MARK: - Navigation

    lazy var deeplinkHandler: DeeplinkHandler = DeeplinkHandler()

    // MARK: - ViewModel Factories

    @MainActor
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            counterUseCase: counterUseCase,
            noteUseCase: noteUseCase
        )
    }

    @MainActor
    func makeNoteListViewModel() -> NoteListViewModel {
        NoteListViewModel(noteUseCase: noteUseCase)
    }
}

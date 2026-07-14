import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    private let counterUseCase: CounterUseCaseProtocol
    private let noteUseCase: NoteUseCaseProtocol

    @Published private(set) var counter: CounterValue = CounterValue()
    @Published private(set) var recentNotes: [Note] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?

    init(counterUseCase: CounterUseCaseProtocol, noteUseCase: NoteUseCaseProtocol) {
        self.counterUseCase = counterUseCase
        self.noteUseCase = noteUseCase
    }

    func loadContent() async {
        isLoading = true
        error = nil

        do {
            async let counterValue = counterUseCase.getCount()
            async let allNotes = noteUseCase.getAll()

            let (counter, notes) = try await (counterValue, allNotes)
            self.counter = counter
            self.recentNotes = Array(notes.sorted { $0.updatedAt > $1.updatedAt }.prefix(3))
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func increment() async {
        do {
            counter = try await counterUseCase.increment()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func decrement() async {
        do {
            counter = try await counterUseCase.decrement()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func reset() async {
        do {
            counter = try await counterUseCase.reset()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

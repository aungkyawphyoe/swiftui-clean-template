import Foundation

// MARK: - Protocol

protocol NoteUseCaseProtocol {
    func getAll() async throws -> [Note]
    func get(byId id: UUID) async throws -> Note?
    func create(title: String, content: String) async throws -> Note
    func update(_ note: Note) async throws
    func delete(_ note: Note) async throws
}

// MARK: - Implementation

final class NoteUseCase: NoteUseCaseProtocol {
    private let repository: NoteRepositoryProtocol

    init(repository: NoteRepositoryProtocol) {
        self.repository = repository
    }

    func getAll() async throws -> [Note] {
        try await repository.getAll()
    }

    func get(byId id: UUID) async throws -> Note? {
        try await repository.get(byId: id)
    }

    func create(title: String, content: String) async throws -> Note {
        let note = Note(title: title, content: content)
        try await repository.save(note)
        return note
    }

    func update(_ note: Note) async throws {
        var updated = note
        updated.updatedAt = Date()
        try await repository.save(updated)
    }

    func delete(_ note: Note) async throws {
        try await repository.delete(note)
    }
}

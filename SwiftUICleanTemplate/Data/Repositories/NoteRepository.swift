import Foundation

final class NoteRepository: NoteRepositoryProtocol {
    private let store: KeyValueStoreProtocol
    private let notesKey = "com.template.notes.list"

    init(store: KeyValueStoreProtocol) {
        self.store = store
    }

    func getAll() async throws -> [Note] {
        let notes: [Note]? = store.value(codableForKey: notesKey)
        return notes ?? []
    }

    func get(byId id: UUID) async throws -> Note? {
        let notes = try await getAll()
        return notes.first { $0.id == id }
    }

    func save(_ note: Note) async throws {
        var notes = try await getAll()
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }
        store.set(codable: notes, forKey: notesKey)
    }

    func delete(_ note: Note) async throws {
        try await delete(byId: note.id)
    }

    func delete(byId id: UUID) async throws {
        var notes = try await getAll()
        notes.removeAll { $0.id == id }
        store.set(codable: notes, forKey: notesKey)
    }
}

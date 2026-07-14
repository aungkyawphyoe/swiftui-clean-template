import Foundation
@testable import SwiftUICleanTemplate

final class MockCounterRepository: CounterRepositoryProtocol {
    var count: CounterValue = CounterValue(value: 0)

    func getCount() async throws -> CounterValue {
        count
    }

    func setCount(_ count: CounterValue) async throws {
        self.count = count
    }
}

final class MockNoteRepository: NoteRepositoryProtocol {
    var notes: [Note] = []

    func getAll() async throws -> [Note] {
        notes
    }

    func get(byId id: UUID) async throws -> Note? {
        notes.first { $0.id == id }
    }

    func save(_ note: Note) async throws {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }
    }

    func delete(_ note: Note) async throws {
        notes.removeAll { $0.id == note.id }
    }

    func delete(byId id: UUID) async throws {
        notes.removeAll { $0.id == id }
    }
}

import Foundation

protocol NoteRepositoryProtocol {
    func getAll() async throws -> [Note]
    func get(byId id: UUID) async throws -> Note?
    func save(_ note: Note) async throws
    func delete(_ note: Note) async throws
    func delete(byId id: UUID) async throws
}

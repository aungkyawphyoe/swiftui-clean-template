import XCTest
@testable import SwiftUICleanTemplate

final class NoteUseCaseTests: XCTestCase {
    var mockRepo: MockNoteRepository!
    var useCase: NoteUseCase!

    override func setUp() async throws {
        mockRepo = MockNoteRepository()
        useCase = NoteUseCase(repository: mockRepo)
    }

    func testGetAllReturnsEmptyInitially() async throws {
        let notes = try await useCase.getAll()
        XCTAssertTrue(notes.isEmpty)
    }

    func testCreateNote() async throws {
        let note = try await useCase.create(title: "Test Title", content: "Test Content")

        XCTAssertEqual(note.title, "Test Title")
        XCTAssertEqual(note.content, "Test Content")
        XCTAssertFalse(note.id == UUID())

        let notes = try await useCase.getAll()
        XCTAssertEqual(notes.count, 1)
        XCTAssertEqual(notes.first?.title, "Test Title")
    }

    func testCreateMultipleNotes() async throws {
        try await useCase.create(title: "Note 1", content: "Content 1")
        try await useCase.create(title: "Note 2", content: "Content 2")

        let notes = try await useCase.getAll()
        XCTAssertEqual(notes.count, 2)
    }

    func testGetNoteById() async throws {
        let created = try await useCase.create(title: "Find Me", content: "Secret content")

        let found = try await useCase.get(byId: created.id)
        XCTAssertNotNil(found)
        XCTAssertEqual(found?.title, "Find Me")
    }

    func testGetNoteByIdReturnsNilForMissing() async throws {
        let found = try await useCase.get(byId: UUID())
        XCTAssertNil(found)
    }

    func testUpdateNote() async throws {
        let note = try await useCase.create(title: "Original", content: "Original content")

        var updated = note
        updated.title = "Updated Title"
        updated.content = "Updated content"

        try await useCase.update(updated)

        let fetched = try await useCase.get(byId: note.id)
        XCTAssertEqual(fetched?.title, "Updated Title")
        XCTAssertEqual(fetched?.content, "Updated content")
    }

    func testUpdateNoteUpdatesTimestamp() async throws {
        let note = try await useCase.create(title: "Time Test", content: "Content")
        let originalDate = note.updatedAt

        try await Task.sleep(nanoseconds: 100_000)

        var updated = note
        updated.title = "New Title"
        try await useCase.update(updated)

        let fetched = try await useCase.get(byId: note.id)
        XCTAssertGreaterThan(fetched!.updatedAt, originalDate)
    }

    func testDeleteNote() async throws {
        let note = try await useCase.create(title: "Delete Me", content: "Bye")
        try await useCase.delete(note)

        let notes = try await useCase.getAll()
        XCTAssertTrue(notes.isEmpty)
    }

    func testDeleteOnlyRemovesTarget() async throws {
        try await useCase.create(title: "Keep", content: "Keep")
        let noteToRemove = try await useCase.create(title: "Remove", content: "Remove")

        try await useCase.delete(noteToRemove)

        let notes = try await useCase.getAll()
        XCTAssertEqual(notes.count, 1)
        XCTAssertEqual(notes.first?.title, "Keep")
    }
}

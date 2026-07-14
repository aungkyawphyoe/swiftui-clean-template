import XCTest
@testable import SwiftUICleanTemplate

@MainActor
final class NoteListViewModelTests: XCTestCase {
    var mockRepo: MockNoteRepository!
    var viewModel: NoteListViewModel!

    override func setUp() async throws {
        mockRepo = MockNoteRepository()
        viewModel = NoteListViewModel(noteUseCase: NoteUseCase(repository: mockRepo))
    }

    func testInitialState() async {
        XCTAssertTrue(viewModel.notes.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
        XCTAssertFalse(viewModel.isShowingAddSheet)
    }

    func testLoadNotes() async {
        mockRepo.notes = [
            Note(title: "A", content: "A"),
            Note(title: "B", content: "B"),
        ]

        await viewModel.loadNotes()

        XCTAssertEqual(viewModel.notes.count, 2)
    }

    func testLoadNotesSortedByDate() async {
        let older = Note(
            title: "Old",
            content: "Old",
            createdAt: Date().addingTimeInterval(-200),
            updatedAt: Date().addingTimeInterval(-200)
        )
        let newer = Note(
            title: "New",
            content: "New",
            createdAt: Date(),
            updatedAt: Date()
        )
        mockRepo.notes = [older, newer]

        await viewModel.loadNotes()

        XCTAssertEqual(viewModel.notes.first?.title, "New")
    }

    func testAddNote() async {
        viewModel.newNoteTitle = "Test Note"
        viewModel.newNoteContent = "Test Content"

        await viewModel.addNote()

        XCTAssertEqual(viewModel.notes.count, 1)
        XCTAssertEqual(viewModel.notes.first?.title, "Test Note")
        XCTAssertEqual(viewModel.notes.first?.content, "Test Content")
        XCTAssertTrue(viewModel.newNoteTitle.isEmpty)
        XCTAssertTrue(viewModel.newNoteContent.isEmpty)
        XCTAssertFalse(viewModel.isShowingAddSheet)
    }

    func testAddNoteWithEmptyTitleDoesNothing() async {
        viewModel.newNoteTitle = ""
        viewModel.newNoteContent = "Some content"

        await viewModel.addNote()

        XCTAssertTrue(viewModel.notes.isEmpty)
    }

    func testAddNoteWithWhitespaceTitleDoesNothing() async {
        viewModel.newNoteTitle = "   "
        viewModel.newNoteContent = "Content"

        await viewModel.addNote()

        XCTAssertTrue(viewModel.notes.isEmpty)
    }

    func testDeleteNote() async {
        mockRepo.notes = [Note(title: "Delete", content: "Me")]
        await viewModel.loadNotes()
        XCTAssertEqual(viewModel.notes.count, 1)

        guard let note = viewModel.notes.first else { return }
        await viewModel.deleteNote(note)

        XCTAssertTrue(viewModel.notes.isEmpty)
    }

    func testEditNoteUpdates() async {
        mockRepo.notes = [Note(title: "Original", content: "Content")]
        await viewModel.loadNotes()

        guard let note = viewModel.notes.first else { return }
        viewModel.editingNote = note
        viewModel.isShowingEditSheet = true

        await viewModel.saveEdit(title: "Updated", content: "Updated Content")

        XCTAssertEqual(viewModel.notes.first?.title, "Updated")
        XCTAssertEqual(viewModel.notes.first?.content, "Updated Content")
    }

    func testEditNoteIndexUpdates() async {
        let noteA = Note(title: "A", content: "A")
        let noteB = Note(title: "B", content: "B")
        mockRepo.notes = [noteA, noteB]
        await viewModel.loadNotes()

        viewModel.editingNote = noteA
        viewModel.isShowingEditSheet = true

        await viewModel.saveEdit(title: "A Updated", content: "A Content")

        XCTAssertEqual(viewModel.notes.count, 2)

        let saved = viewModel.notes.first { $0.id == noteA.id }
        XCTAssertEqual(saved?.title, "A Updated")
    }

    func testLoadNotesHandlesError() async {
        // Simulate an error by using a repository that throws
        let failingRepo = FailingNoteRepository()
        viewModel = NoteListViewModel(noteUseCase: NoteUseCase(repository: failingRepo))

        await viewModel.loadNotes()

        XCTAssertTrue(viewModel.notes.isEmpty)
        XCTAssertNotNil(viewModel.error)
    }
}

// MARK: - Failing Repository for Error Testing

private final class FailingNoteRepository: NoteRepositoryProtocol {
    func getAll() async throws -> [Note] {
        throw NSError(domain: "test", code: -1, userInfo: [NSLocalizedDescriptionKey: "Test error"])
    }

    func get(byId id: UUID) async throws -> Note? {
        throw NSError(domain: "test", code: -1, userInfo: nil)
    }

    func save(_ note: Note) async throws {
        throw NSError(domain: "test", code: -1, userInfo: nil)
    }

    func delete(_ note: Note) async throws {
        throw NSError(domain: "test", code: -1, userInfo: nil)
    }

    func delete(byId id: UUID) async throws {
        throw NSError(domain: "test", code: -1, userInfo: nil)
    }
}

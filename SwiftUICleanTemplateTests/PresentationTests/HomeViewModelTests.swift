import XCTest
@testable import SwiftUICleanTemplate

@MainActor
final class HomeViewModelTests: XCTestCase {
    var mockCounterRepo: MockCounterRepository!
    var mockNoteRepo: MockNoteRepository!
    var viewModel: HomeViewModel!

    override func setUp() async throws {
        mockCounterRepo = MockCounterRepository()
        mockNoteRepo = MockNoteRepository()
        viewModel = HomeViewModel(
            counterUseCase: CounterUseCase(repository: mockCounterRepo),
            noteUseCase: NoteUseCase(repository: mockNoteRepo)
        )
    }

    func testInitialState() async {
        XCTAssertEqual(viewModel.counter.value, 0)
        XCTAssertTrue(viewModel.recentNotes.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
    }

    func testLoadContent() async {
        mockCounterRepo.count = CounterValue(value: 42)
        mockNoteRepo.notes = [
            Note(title: "Note 1", content: "Content 1"),
            Note(title: "Note 2", content: "Content 2"),
        ]

        await viewModel.loadContent()

        XCTAssertEqual(viewModel.counter.value, 42)
        XCTAssertEqual(viewModel.recentNotes.count, 2)
        XCTAssertNil(viewModel.error)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testIncrement() async {
        await viewModel.increment()
        XCTAssertEqual(viewModel.counter.value, 1)
    }

    func testDecrement() async {
        mockCounterRepo.count = CounterValue(value: 5)
        await viewModel.loadContent()

        await viewModel.decrement()
        XCTAssertEqual(viewModel.counter.value, 4)
    }

    func testDecrementDoesNotGoBelowZero() async {
        await viewModel.decrement()
        XCTAssertEqual(viewModel.counter.value, 0)
    }

    func testReset() async {
        mockCounterRepo.count = CounterValue(value: 100)
        await viewModel.loadContent()

        await viewModel.reset()
        XCTAssertEqual(viewModel.counter.value, 0)
    }

    func testRecentNotesLimitedToThree() async {
        mockNoteRepo.notes = (1...5).map { i in
            Note(title: "Note \(i)", content: "Content \(i)")
        }

        await viewModel.loadContent()

        XCTAssertEqual(viewModel.recentNotes.count, 3)
    }

    func testRecentNotesSortedByDate() async {
        mockNoteRepo.notes = [
            Note(title: "Old", content: "Old", createdAt: Date().addingTimeInterval(-100), updatedAt: Date().addingTimeInterval(-100)),
            Note(title: "New", content: "New", createdAt: Date(), updatedAt: Date()),
        ]

        await viewModel.loadContent()

        XCTAssertEqual(viewModel.recentNotes.first?.title, "New")
    }
}

import XCTest
@testable import SwiftUICleanTemplate

final class CounterUseCaseTests: XCTestCase {
    var mockRepo: MockCounterRepository!
    var useCase: CounterUseCase!

    override func setUp() async throws {
        mockRepo = MockCounterRepository()
        useCase = CounterUseCase(repository: mockRepo)
    }

    func testInitialCountIsZero() async throws {
        let count = try await useCase.getCount()
        XCTAssertEqual(count.value, 0)
    }

    func testIncrementIncreasesCountByOne() async throws {
        let result = try await useCase.increment()
        XCTAssertEqual(result.value, 1)

        let count = try await useCase.getCount()
        XCTAssertEqual(count.value, 1)
    }

    func testMultipleIncrements() async throws {
        var result = try await useCase.increment()
        XCTAssertEqual(result.value, 1)

        result = try await useCase.increment()
        XCTAssertEqual(result.value, 2)

        result = try await useCase.increment()
        XCTAssertEqual(result.value, 3)
    }

    func testDecrementDecreasesCount() async throws {
        mockRepo.count = CounterValue(value: 5)

        let result = try await useCase.decrement()
        XCTAssertEqual(result.value, 4)
    }

    func testDecrementDoesNotGoBelowZero() async throws {
        let result = try await useCase.decrement()
        XCTAssertEqual(result.value, 0)
    }

    func testResetSetsCountToZero() async throws {
        mockRepo.count = CounterValue(value: 10)

        let result = try await useCase.reset()
        XCTAssertEqual(result.value, 0)
    }

    func testIncrementThenDecrement() async throws {
        _ = try await useCase.increment()
        _ = try await useCase.increment()
        _ = try await useCase.increment()

        _ = try await useCase.decrement()

        let count = try await useCase.getCount()
        XCTAssertEqual(count.value, 2)
    }
}

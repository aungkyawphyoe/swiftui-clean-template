import Foundation

// MARK: - Protocol

protocol CounterUseCaseProtocol {
    func getCount() async throws -> CounterValue
    func increment() async throws -> CounterValue
    func decrement() async throws -> CounterValue
    func reset() async throws -> CounterValue
}

// MARK: - Implementation

final class CounterUseCase: CounterUseCaseProtocol {
    private let repository: CounterRepositoryProtocol

    init(repository: CounterRepositoryProtocol) {
        self.repository = repository
    }

    func getCount() async throws -> CounterValue {
        try await repository.getCount()
    }

    func increment() async throws -> CounterValue {
        let current = try await repository.getCount()
        let newValue = CounterValue(value: current.value + 1)
        try await repository.setCount(newValue)
        return newValue
    }

    func decrement() async throws -> CounterValue {
        let current = try await repository.getCount()
        let newValue = CounterValue(value: max(0, current.value - 1))
        try await repository.setCount(newValue)
        return newValue
    }

    func reset() async throws -> CounterValue {
        let resetValue = CounterValue(value: 0)
        try await repository.setCount(resetValue)
        return resetValue
    }
}

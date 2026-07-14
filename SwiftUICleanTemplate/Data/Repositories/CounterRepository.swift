import Foundation

final class CounterRepository: CounterRepositoryProtocol {
    private let store: KeyValueStoreProtocol
    private let countKey = "com.template.counter.value"

    init(store: KeyValueStoreProtocol) {
        self.store = store
    }

    func getCount() async throws -> CounterValue {
        let stored: Int? = store.value(forKey: countKey)
        return CounterValue(value: stored ?? 0)
    }

    func setCount(_ count: CounterValue) async throws {
        store.set(count.value, forKey: countKey)
    }
}

import Foundation

protocol CounterRepositoryProtocol {
    func getCount() async throws -> CounterValue
    func setCount(_ count: CounterValue) async throws
}

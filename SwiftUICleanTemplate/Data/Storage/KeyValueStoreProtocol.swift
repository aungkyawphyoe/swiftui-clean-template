import Foundation

protocol KeyValueStoreProtocol {
    func value<T>(forKey key: String) -> T?
    func value<T: Codable>(codableForKey key: String) -> T?
    func set<T>(_ value: T, forKey key: String)
    func set<T: Codable>(codable value: T, forKey key: String)
    func remove(forKey key: String)
    func clear()
}

import Foundation

final class UserDefaultsStore: KeyValueStoreProtocol {
    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        defaults: UserDefaults = .standard,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.defaults = defaults
        self.encoder = encoder
        self.decoder = decoder
    }

    // MARK: - Value Types

    func value<T>(forKey key: String) -> T? {
        defaults.value(forKey: key) as? T
    }

    func set<T>(_ value: T, forKey key: String) {
        defaults.set(value, forKey: key)
    }

    // MARK: - Codable Types

    func value<T: Codable>(codableForKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    func set<T: Codable>(codable value: T, forKey key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    // MARK: - Removal

    func remove(forKey key: String) {
        defaults.removeObject(forKey: key)
    }

    func clear() {
        guard let domain = Bundle.main.bundleIdentifier else { return }
        defaults.removePersistentDomain(forName: domain)
    }
}

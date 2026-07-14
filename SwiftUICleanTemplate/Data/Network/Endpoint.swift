import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

protocol Endpoint {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
    var queryParameters: [String: String] { get }
}

extension Endpoint {
    var baseURL: URL {
        guard let url = URL(string: "https://api.example.com") else {
            fatalError("Invalid base URL")
        }
        return url
    }

    var headers: [String: String] {
        ["Content-Type": "application/json"]
    }

    var body: Data? { nil }

    var queryParameters: [String: String] { [:] }
}

import Foundation

enum Deeplink: Equatable {
    case counter
    case notes
    case note(id: UUID)
    case unknown

    init(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            self = .unknown
            return
        }

        let pathComponents = components.path
            .split(separator: "/")
            .filter { !$0.isEmpty }
            .map(String.init)

        guard let host = components.host?.lowercased() else {
            self = .unknown
            return
        }

        let allComponents = [host] + pathComponents

        switch allComponents.count {
        case 1:
            switch allComponents[0] {
            case "counter":
                self = .counter
            case "notes":
                self = .notes
            default:
                self = .unknown
            }
        case 2 where allComponents[0] == "notes":
            let idString = allComponents[1]
            if let id = UUID(uuidString: idString) {
                self = .note(id: id)
            } else {
                self = .unknown
            }
        default:
            self = .unknown
        }
    }
}

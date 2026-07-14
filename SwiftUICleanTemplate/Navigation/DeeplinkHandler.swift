import Foundation

final class DeeplinkHandler {
    var onDeeplink: ((Deeplink) -> Void)?

    func handle(_ url: URL) {
        let deeplink = Deeplink(url: url)
        onDeeplink?(deeplink)
    }

    func setHandler(_ handler: @escaping (Deeplink) -> Void) {
        onDeeplink = handler
    }
}

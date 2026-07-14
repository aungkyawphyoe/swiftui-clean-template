import SwiftUI

@main
struct SwiftUICleanTemplateApp: App {
    @StateObject private var appContainer = AppContainer()

    @State private var selectedTab: Tab = .home

    enum Tab: String, CaseIterable {
        case home = "Home"
        case notes = "Notes"
    }

    var body: some Scene {
        WindowGroup {
            ContentView(selectedTab: $selectedTab)
                .environmentObject(appContainer)
                .onOpenURL { url in
                    appContainer.deeplinkHandler.handle(url)
                }
                .onAppear {
                    appContainer.deeplinkHandler.setHandler { deeplink in
                        handleDeeplink(deeplink)
                    }
                }
        }
    }

    private func handleDeeplink(_ deeplink: Deeplink) {
        switch deeplink {
        case .counter:
            selectedTab = .home
        case .notes:
            selectedTab = .notes
        case .note:
            selectedTab = .notes
        case .unknown:
            break
        }
    }
}

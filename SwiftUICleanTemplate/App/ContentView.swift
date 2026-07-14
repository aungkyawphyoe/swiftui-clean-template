import SwiftUI

struct ContentView: View {
    @Binding var selectedTab: SwiftUICleanTemplateApp.Tab
    @EnvironmentObject var appContainer: AppContainer

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(viewModel: appContainer.makeHomeViewModel())
            }
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(SwiftUICleanTemplateApp.Tab.home)

            NavigationStack {
                NoteListView(viewModel: appContainer.makeNoteListViewModel())
            }
            .tabItem {
                Label("Notes", systemImage: "note.text")
            }
            .tag(SwiftUICleanTemplateApp.Tab.notes)
        }
    }
}

#Preview {
    ContentView(selectedTab: .constant(.home))
        .environmentObject(AppContainer())
}

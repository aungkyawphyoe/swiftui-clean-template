import SwiftUI

struct AppTable<Data: Identifiable, Row: View>: View {
    let data: [Data]
    @ViewBuilder let row: (Data) -> Row
    let onDelete: ((IndexSet) -> Void)?

    init(
        data: [Data],
        @ViewBuilder row: @escaping (Data) -> Row,
        onDelete: ((IndexSet) -> Void)? = nil
    ) {
        self.data = data
        self.row = row
        self.onDelete = onDelete
    }

    var body: some View {
        if data.isEmpty {
            ContentUnavailableView(
                "No Items",
                systemImage: "tray",
                description: Text("Your list is empty.")
            )
        } else {
            List {
                ForEach(data) { item in
                    row(item)
                }
                .onDelete(perform: onDelete)
            }
            .listStyle(.plain)
        }
    }
}

#Preview {
    struct Item: Identifiable {
        let id = UUID()
        let name: String
    }

    let items = [
        Item(name: "Alpha"),
        Item(name: "Beta"),
        Item(name: "Gamma"),
    ]

    return NavigationStack {
        AppTable(data: items) { item in
            Text(item.name)
        }
    }
}

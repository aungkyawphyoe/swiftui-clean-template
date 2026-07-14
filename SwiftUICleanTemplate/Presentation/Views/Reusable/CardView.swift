import SwiftUI

struct CardView<Content: View>: View {
    @ViewBuilder let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.sRGB, red: 1, green: 1, blue: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    CardView {
        VStack(alignment: .leading, spacing: 8) {
            Text("Card Title").font(.headline)
            Text("This is a reusable card component with shadow and rounded corners.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }
    .padding()
}

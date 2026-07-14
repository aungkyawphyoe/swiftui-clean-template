import SwiftUI

struct HeaderView: View {
    let title: String
    let subtitle: String?

    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "swift")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)

            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    HeaderView(title: "Welcome", subtitle: "SwiftUI Clean Architecture")
}

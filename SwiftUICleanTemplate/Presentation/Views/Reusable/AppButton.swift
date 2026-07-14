import SwiftUI

struct AppButton: View {
    let title: String
    let systemImage: String?
    let style: AppButtonStyle
    let action: () async -> Void

    @State private var isPerforming = false

    enum AppButtonStyle {
        case primary
        case secondary
        case ghost
    }

    init(
        title: String,
        systemImage: String? = nil,
        style: AppButtonStyle = .primary,
        action: @escaping () async -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.action = action
    }

    var body: some View {
        Button {
            isPerforming = true
            Task {
                await action()
                isPerforming = false
            }
        } label: {
            HStack(spacing: 8) {
                if isPerforming {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.8)
                }

                if let systemImage {
                    Image(systemName: systemImage)
                }

                Text(title)
            }
            .font(.subheadline.weight(.semibold))
            .frame(minWidth: style == .ghost ? 0 : 60)
            .padding(.horizontal, style == .ghost ? 8 : 20)
            .padding(.vertical, style == .ghost ? 8 : 12)
            .foregroundStyle(foregroundColor)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: style == .secondary ? 1 : 0)
            )
        }
        .disabled(isPerforming)
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:
            return .white
        case .secondary:
            return .primary
        case .ghost:
            return .accentColor
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            return .accentColor
        case .secondary:
            return Color.gray.opacity(0.12)
        case .ghost:
            return .clear
        }
    }

    private var borderColor: Color {
        switch style {
        case .secondary:
            return Color.gray.opacity(0.25)
        default:
            return .clear
        }
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    VStack(spacing: 16) {
        AppButton(title: "Primary", style: .primary) {}
        AppButton(title: "Secondary", style: .secondary) {}
        AppButton(title: "Ghost", style: .ghost) {}
    }
    .padding()
}

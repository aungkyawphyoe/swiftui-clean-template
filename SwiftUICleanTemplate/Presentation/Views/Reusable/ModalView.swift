import SwiftUI

struct ModalView<Content: View>: View {
    @Binding var isPresented: Bool
    @ViewBuilder let content: Content

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation(.easeInOut) {
                            isPresented = false
                        }
                    }

                VStack(spacing: 0) {
                    // Drag handle
                    RoundedRectangle(cornerRadius: 2.5)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 36, height: 5)
                        .padding(.top, 10)

                    content
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.background)
                        .shadow(color: .black.opacity(0.15), radius: 20, y: -5)
                )
                .transition(.move(edge: .bottom))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
}

// MARK: - Convenience Modifier

extension View {
    func modal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        overlay(
            ModalView(isPresented: isPresented, content: content)
        )
    }
}

#Preview {
    struct Preview: View {
        @State var show = false
        var body: some View {
            VStack {
                Button("Show Modal") { show.toggle() }
            }
            .modal(isPresented: $show) {
                VStack(spacing: 12) {
                    Text("Modal Content")
                        .font(.headline)
                    Text("This is a reusable modal component.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    Button("Dismiss") { show = false }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }
    return Preview()
}

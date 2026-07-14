import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                HeaderView(
                    title: "SwiftUI Clean",
                    subtitle: "Architecture Template"
                )

                counterSection

                if !viewModel.recentNotes.isEmpty {
                    recentNotesSection
                }

                if let error = viewModel.error {
                    errorBanner(error)
                }
            }
            .padding()
        }
        .task {
            await viewModel.loadContent()
        }
    }

    // MARK: - Counter Section

    private var counterSection: some View {
        CardView {
            VStack(spacing: 20) {
                Text("Counter")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("\(viewModel.counter.value)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(.tint)
                    .contentTransition(.numericText())

                HStack(spacing: 16) {
                    AppButton(title: "-", style: .secondary) {
                        await viewModel.decrement()
                    }

                    AppButton(title: "Reset", style: .ghost) {
                        await viewModel.reset()
                    }

                    AppButton(title: "+", style: .primary) {
                        await viewModel.increment()
                    }
                }
            }
        }
    }

    // MARK: - Recent Notes

    private var recentNotesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Notes")
                .font(.headline)

            ForEach(viewModel.recentNotes) { note in
                NoteRow(note: note)
            }
        }
    }

    // MARK: - Error Banner

    private func errorBanner(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    NavigationStack {
        HomeView(viewModel: HomeViewModel(
            counterUseCase: CounterUseCase(repository: CounterRepository(store: UserDefaultsStore())),
            noteUseCase: NoteUseCase(repository: NoteRepository(store: UserDefaultsStore()))
        ))
    }
}

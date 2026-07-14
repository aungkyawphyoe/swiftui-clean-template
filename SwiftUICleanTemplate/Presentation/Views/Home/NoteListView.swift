import SwiftUI

struct NoteListView: View {
    @StateObject private var viewModel: NoteListViewModel

    init(viewModel: NoteListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        List {
            if viewModel.notes.isEmpty {
                ContentUnavailableView(
                    "No Notes",
                    systemImage: "note.text",
                    description: Text("Tap + to create your first note")
                )
            } else {
                ForEach(viewModel.notes) { note in
                    Button {
                        viewModel.editNote(note)
                    } label: {
                        NoteRow(note: note)
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { indexSet in
                    Task {
                        for index in indexSet {
                            await viewModel.deleteNote(viewModel.notes[index])
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Notes")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    viewModel.isShowingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $viewModel.isShowingAddSheet) {
            addNoteSheet
        }
        .sheet(isPresented: $viewModel.isShowingEditSheet) {
            editNoteSheet
        }
        .task {
            await viewModel.loadNotes()
        }
    }

    // MARK: - Add Note Sheet

    private var addNoteSheet: some View {
        NavigationStack {
            noteForm(
                title: $viewModel.newNoteTitle,
                content: $viewModel.newNoteContent
            )
            .navigationTitle("New Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.isShowingAddSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await viewModel.addNote() }
                    }
                    .disabled(viewModel.newNoteTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    // MARK: - Edit Note Sheet

    @ViewBuilder
    private var editNoteSheet: some View {
        if let note = viewModel.editingNote {
            NavigationStack {
                let titleBinding = Binding<String>(
                    get: { note.title },
                    set: { viewModel.editingNote?.title = $0 }
                )
                let contentBinding = Binding<String>(
                    get: { note.content },
                    set: { viewModel.editingNote?.content = $0 }
                )

                noteForm(
                    title: titleBinding,
                    content: contentBinding
                )
                .navigationTitle("Edit Note")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            viewModel.isShowingEditSheet = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            Task {
                                await viewModel.saveEdit(
                                    title: titleBinding.wrappedValue,
                                    content: contentBinding.wrappedValue
                                )
                            }
                        }
                        .disabled(titleBinding.wrappedValue.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }

    // MARK: - Reusable Note Form

    private func noteForm(
        title: Binding<String>,
        content: Binding<String>
    ) -> some View {
        Form {
            Section("Title") {
                TextField("Note title", text: title)
            }

            Section("Content") {
                TextEditor(text: content)
                    .frame(minHeight: 150)
            }
        }
    }
}

#Preview {
    NavigationStack {
        NoteListView(viewModel: NoteListViewModel(
            noteUseCase: NoteUseCase(repository: NoteRepository(store: UserDefaultsStore()))
        ))
    }
}

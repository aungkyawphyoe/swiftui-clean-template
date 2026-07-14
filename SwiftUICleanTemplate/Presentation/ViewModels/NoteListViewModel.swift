import Foundation

@MainActor
final class NoteListViewModel: ObservableObject {
    private let noteUseCase: NoteUseCaseProtocol

    @Published private(set) var notes: [Note] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: String?
    @Published var isShowingAddSheet = false

    // Editing state
    @Published var editingNote: Note?
    @Published var isShowingEditSheet = false

    // New note form
    @Published var newNoteTitle = ""
    @Published var newNoteContent = ""

    init(noteUseCase: NoteUseCaseProtocol) {
        self.noteUseCase = noteUseCase
    }

    func loadNotes() async {
        isLoading = true
        error = nil

        do {
            notes = try await noteUseCase.getAll()
                .sorted { $0.updatedAt > $1.updatedAt }
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func addNote() async {
        guard !newNoteTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        do {
            let note = try await noteUseCase.create(
                title: newNoteTitle.trimmingCharacters(in: .whitespaces),
                content: newNoteContent.trimmingCharacters(in: .whitespaces)
            )
            notes.insert(note, at: 0)
            newNoteTitle = ""
            newNoteContent = ""
            isShowingAddSheet = false
        } catch {
            self.error = error.localizedDescription
        }
    }

    func editNote(_ note: Note) {
        editingNote = note
        isShowingEditSheet = true
    }

    func saveEdit(title: String, content: String) async {
        guard var note = editingNote else { return }
        note.title = title
        note.content = content

        do {
            try await noteUseCase.update(note)
            if let index = notes.firstIndex(where: { $0.id == note.id }) {
                notes[index] = note
            }
            editingNote = nil
            isShowingEditSheet = false
        } catch {
            self.error = error.localizedDescription
        }
    }

    func deleteNote(_ note: Note) async {
        do {
            try await noteUseCase.delete(note)
            notes.removeAll { $0.id == note.id }
        } catch {
            self.error = error.localizedDescription
        }
    }
}

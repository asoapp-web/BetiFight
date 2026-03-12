import SwiftUI

struct NoteDetailView: View {
    let noteId: String
    let onDismiss: () -> Void

    @State private var note: Note?
    @State private var showEditor = false

    var body: some View {
        Group {
            if let note = note {
                content(note)
            } else {
                ProgressView()
                    .tint(Color.bfPrimaryGreen)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    showEditor = true
                }
                .foregroundStyle(Color.bfPrimaryGreen)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { note = BetiFightNotesStore.shared.note(byId: noteId) }
        .onChange(of: showEditor) { _, isShowing in
            if !isShowing { note = BetiFightNotesStore.shared.note(byId: noteId) }
        }
        .sheet(isPresented: $showEditor) {
            NoteEditorView(noteId: noteId) {
                showEditor = false
            }
        }
    }

    private func content(_ note: Note) -> some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 20) {
                if !note.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(note.text)
                        .font(.system(size: 16))
                        .foregroundStyle(Color.bfTextPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let data = note.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                if note.linkedMatchSummary != nil || note.linkedTeamName != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Links")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.bfGrayText)
                        HStack(spacing: 8) {
                            if let s = note.linkedMatchSummary {
                                HStack(spacing: 6) {
                                    Image(systemName: "sportscourt")
                                        .font(.system(size: 12))
                                    Text(s)
                                        .font(.system(size: 14))
                                }
                                .foregroundStyle(Color.bfTextPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.bfBackgroundCard)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            if let n = note.linkedTeamName {
                                HStack(spacing: 6) {
                                    Image(systemName: "person.3")
                                        .font(.system(size: 12))
                                    Text(n)
                                        .font(.system(size: 14))
                                }
                                .foregroundStyle(Color.bfTextPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.bfBackgroundCard)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                        }
                    }
                }

                Text("Updated \(note.updatedAt.bfFormatted(style: .dateTime))")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.bfGrayText)
            }
            .padding(20)
        }
        .background(CustomBackground())
    }
}

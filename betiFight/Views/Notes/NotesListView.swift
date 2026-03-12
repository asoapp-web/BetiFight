import SwiftUI

struct NotesListView: View {
    @State private var notes = BetiFightNotesStore.shared.notes
    @State private var selectedNoteId: String?

    var body: some View {
        NavigationStack {
            ZStack {
                CustomBackground()
                if notes.isEmpty {
                    EmptyStateView(
                        icon: "note.text",
                        title: "No Notes",
                        message: "Tap + to create a note with text, photo, video, and optional links to matches or teams.",
                        buttonTitle: "New Note",
                        action: { selectedNoteId = "" }
                    )
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(notes) { note in
                                Button {
                                    selectedNoteId = note.id
                                } label: {
                                    NoteRowView(note: note)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Notes")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        selectedNoteId = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.bfPrimaryGreen)
                    }
                }
            }
            .preferredColorScheme(.dark)
            .onAppear { notes = BetiFightNotesStore.shared.notes }
            .onChange(of: selectedNoteId) { _, _ in
                notes = BetiFightNotesStore.shared.notes
            }
            .navigationDestination(item: $selectedNoteId) { id in
                if id.isEmpty {
                    NoteEditorView(noteId: id) {
                        selectedNoteId = nil
                        notes = BetiFightNotesStore.shared.notes
                    }
                } else {
                    NoteDetailView(noteId: id) {
                        selectedNoteId = nil
                        notes = BetiFightNotesStore.shared.notes
                    }
                }
            }
        }
    }
}

struct NoteRowView: View {
    let note: Note

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let data = note.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.bfPrimaryGreen.opacity(0.2))
                        .frame(width: 56, height: 56)
                    Image(systemName: "note.text")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.bfPrimaryGreen)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(note.titlePreview)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.bfTextPrimary)
                    .lineLimit(2)
                Text(note.updatedAt.bfFormatted(style: .dateTime))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.bfGrayText)
                if note.linkedMatchSummary != nil || note.linkedTeamName != nil {
                    HStack(spacing: 6) {
                        if let s = note.linkedMatchSummary {
                            Label(s, systemImage: "sportscourt")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.bfGrayText)
                        }
                        if let n = note.linkedTeamName {
                            Label(n, systemImage: "person.3")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.bfGrayText)
                        }
                    }
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.bfGrayText.opacity(0.6))
        }
        .padding(14)
        .background(Color.bfBackgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

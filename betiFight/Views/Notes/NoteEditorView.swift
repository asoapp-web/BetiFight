import SwiftUI

struct NoteEditorView: View {
    let noteId: String
    let onDismiss: () -> Void

    @State private var note: Note
    @State private var bfShowPhotoSource = false
    @State private var bfShowImagePicker = false
    @State private var bfImagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var bfShowMatchPicker = false
    @State private var bfShowTeamPicker = false
    @FocusState private var textFocused: Bool

    init(noteId: String, onDismiss: @escaping () -> Void) {
        self.noteId = noteId
        self.onDismiss = onDismiss
        let note: Note
        if noteId.isEmpty {
            note = Note()
        } else if let existing = BetiFightNotesStore.shared.note(byId: noteId) {
            note = existing
        } else {
            note = Note(id: noteId)
        }
        _note = State(initialValue: note)
    }

    var body: some View {
        ZStack {
            CustomBackground()
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Text")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.bfGrayText)
                        TextEditor(text: $note.text)
                            .font(.system(size: 16))
                            .foregroundStyle(Color.bfTextPrimary)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 120)
                            .padding(12)
                            .background(Color.bfBackgroundCard)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .focused($textFocused)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Attachments")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.bfGrayText)
                        HStack(spacing: 12) {
                            if note.imageData != nil {
                                thumbnailImage
                            } else {
                                Button {
                                    bfShowPhotoSource = true
                                } label: {
                                    Label("Photo", systemImage: "photo.badge.plus")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(Color.bfPrimaryGreen)
                                        .frame(height: 44)
                                        .padding(.horizontal, 14)
                                        .background(Color.bfPrimaryGreen.opacity(0.15))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Links")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.bfGrayText)
                        HStack(spacing: 8) {
                            if let summary = note.linkedMatchSummary {
                                ChipView(title: summary, icon: "sportscourt") {
                                    note.linkedMatchId = nil
                                    note.linkedMatchSummary = nil
                                }
                            } else {
                                Button {
                                    bfShowMatchPicker = true
                                } label: {
                                    Label("Match", systemImage: "sportscourt")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(Color.bfGrayText)
                                }
                                .buttonStyle(.plain)
                            }
                            if let name = note.linkedTeamName {
                                ChipView(title: name, icon: "person.3") {
                                    note.linkedTeamId = nil
                                    note.linkedTeamName = nil
                                }
                            } else {
                                Button {
                                    bfShowTeamPicker = true
                                } label: {
                                    Label("Team", systemImage: "person.3")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(Color.bfGrayText)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            bfSave()
                            onDismiss()
                        } label: {
                            Text("Save")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.bfPrimaryGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        if !noteId.isEmpty {
                            Button(role: .destructive) {
                                BetiFightNotesStore.shared.delete(noteId: note.id)
                                onDismiss()
                            } label: {
                                Text("Delete")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(Color.bfError)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(noteId.isEmpty ? "New Note" : "Edit Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.bfBackground.opacity(0.9), for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $bfShowImagePicker) {
            BetiFightImagePicker(bfSourceType: bfImagePickerSource) { image in
                note.imageData = image.jpegData(compressionQuality: 0.8)
            }
        }
        .confirmationDialog("Add Photo", isPresented: $bfShowPhotoSource) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Camera") {
                    BetiFightPhotoPermission.bfRequestCameraAccess { granted in
                        if granted { bfImagePickerSource = .camera; bfShowImagePicker = true }
                    }
                }
            }
            if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
                Button("Photo Library") {
                    BetiFightPhotoPermission.bfRequestPhotoLibraryAccess { granted in
                        if granted { bfImagePickerSource = .photoLibrary; bfShowImagePicker = true }
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Choose photo source") }
        .sheet(isPresented: $bfShowMatchPicker) {
            MatchPickerView { match in
                note.linkedMatchId = match.id
                note.linkedMatchSummary = "\(match.homeTeamName) vs \(match.awayTeamName), \(match.date.bfFormatted(style: .shortDate))"
                bfShowMatchPicker = false
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $bfShowTeamPicker) {
            TeamPickerView { team in
                note.linkedTeamId = team.id
                note.linkedTeamName = team.name
                bfShowTeamPicker = false
            }
            .presentationDetents([.medium, .large])
        }
        .preferredColorScheme(.dark)
    }

    private var thumbnailImage: some View {
        Group {
            if let data = note.imageData, let uiImage = UIImage(data: data) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Button {
                        note.imageData = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    .offset(x: 6, y: -6)
                }
            }
        }
    }

    private func bfSave() {
        var n = note
        n.updatedAt = Date()
        if noteId.isEmpty {
            BetiFightNotesStore.shared.add(n)
        } else {
            BetiFightNotesStore.shared.update(n)
        }
    }
}

struct ChipView: View {
    let title: String
    let icon: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11))
            Text(title)
                .font(.system(size: 13))
                .lineLimit(1)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
            }
        }
        .foregroundStyle(Color.bfTextPrimary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.bfBackgroundCard)
        .clipShape(Capsule())
    }
}

struct MatchPickerView: View {
    @State private var matches: [BetiFightMatch] = []
    @State private var searchText = ""
    @State private var loading = true
    @State private var bfMatchFilter: MatchDateFilter = .today
    @State private var bfCustomFilterDate = Date()
    @State private var bfShowDatePicker = false
    let onSelect: (BetiFightMatch) -> Void

    private var dateFilteredMatches: [BetiFightMatch] {
        let cal = Calendar.current
        switch bfMatchFilter {
        case .live:
            return matches.filter { $0.isLive }.sorted { $0.date < $1.date }
        case .today:
            return matches.filter { cal.isDate($0.date, inSameDayAs: Date()) }.sorted { $0.date < $1.date }
        case .yesterday:
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: Date()) else { return [] }
            return matches.filter { cal.isDate($0.date, inSameDayAs: yesterday) }.sorted { $0.date < $1.date }
        case .dayBeforeYesterday:
            guard let dayBefore = cal.date(byAdding: .day, value: -2, to: Date()) else { return [] }
            return matches.filter { cal.isDate($0.date, inSameDayAs: dayBefore) }.sorted { $0.date < $1.date }
        case .custom:
            return matches.filter { cal.isDate($0.date, inSameDayAs: bfCustomFilterDate) }.sorted { $0.date < $1.date }
        }
    }

    private var filteredMatches: [BetiFightMatch] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return dateFilteredMatches }
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        return dateFilteredMatches.filter {
            $0.homeTeamName.localizedCaseInsensitiveContains(q) ||
            $0.awayTeamName.localizedCaseInsensitiveContains(q) ||
            $0.leagueName.localizedCaseInsensitiveContains(q) ||
            matchDateContains(match: $0, query: q)
        }
    }

    private func matchDateContains(match: BetiFightMatch, query: String) -> Bool {
        let dateStr = match.date.bfFormatted(style: .dateTime).lowercased()
        let shortStr = match.date.bfFormatted(style: .shortDate).lowercased()
        return dateStr.contains(query) || shortStr.contains(query)
    }

    private var bfFilterTitle: String {
        bfMatchFilter == .custom ? bfCustomFilterDate.bfFormatted(style: .shortDate) : bfMatchFilter.title
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if !matches.isEmpty {
                    matchFilterBar
                }
                Group {
                    if loading {
                        ProgressView()
                            .tint(Color.bfPrimaryGreen)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if matches.isEmpty {
                        Text("No matches. Open Home tab first, then try again.")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.bfGrayText)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List {
                            ForEach(filteredMatches) { match in
                                Button {
                                    onSelect(match)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("\(match.homeTeamName) vs \(match.awayTeamName)")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundStyle(Color.bfTextPrimary)
                                        HStack(spacing: 8) {
                                            Text(match.date.bfFormatted(style: .dateTime))
                                                .font(.system(size: 12))
                                                .foregroundStyle(Color.bfGrayText)
                                            Text("·")
                                                .foregroundStyle(Color.bfGrayText)
                                            Text(match.leagueName)
                                                .font(.system(size: 12))
                                                .foregroundStyle(Color.bfGrayText)
                                                .lineLimit(1)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .searchable(text: $searchText, prompt: "Team names, league, or date")
                    }
                }
            }
            .navigationTitle("Link to Match")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .task {
                await MatchesListViewModel.shared.loadMatches()
                matches = MatchesListViewModel.shared.matches
                loading = false
            }
            .sheet(isPresented: $bfShowDatePicker) {
                NavigationStack {
                    DatePicker("Choose date", selection: $bfCustomFilterDate, in: Date().addingTimeInterval(-60*60*24*365)...Date().addingTimeInterval(60*60*24*365), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(Color.bfPrimaryGreen)
                        .padding()
                    .background(Color.bfBackground)
                    .navigationTitle("Select date")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") {
                                bfMatchFilter = .custom
                                bfShowDatePicker = false
                            }
                            .foregroundStyle(Color.bfPrimaryGreen)
                        }
                    }
                    .preferredColorScheme(.dark)
                }
            }
        }
    }

    private var matchFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach([MatchDateFilter.live, .today, .yesterday], id: \.rawValue) { filter in
                    Button {
                        bfMatchFilter = filter
                    } label: {
                        Text(filter.shortTitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(bfMatchFilter == filter ? .white : Color.bfGrayText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(bfMatchFilter == filter ? Color.bfPrimaryGreen : Color.bfBackgroundCard)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    bfShowDatePicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(bfMatchFilter == .custom ? bfFilterTitle : "Date")
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                        Image(systemName: "calendar")
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(bfMatchFilter == .custom ? .white : Color.bfGrayText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(bfMatchFilter == .custom ? Color.bfPrimaryGreen : Color.bfBackgroundCard)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.bfBackground.opacity(0.5))
    }
}

struct TeamPickerView: View {
    @State private var teams: [Team] = []
    @State private var searchText = ""
    @State private var loading = true
    let onSelect: (Team) -> Void

    private var filteredTeams: [Team] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return teams }
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        return teams.filter {
            $0.name.localizedCaseInsensitiveContains(q) ||
            $0.fullName.localizedCaseInsensitiveContains(q) ||
            ($0.city?.localizedCaseInsensitiveContains(q) ?? false) ||
            ($0.abbreviation?.localizedCaseInsensitiveContains(q) ?? false) ||
            ($0.division?.localizedCaseInsensitiveContains(q) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    ProgressView()
                        .tint(Color.bfPrimaryGreen)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if teams.isEmpty {
                    Text("No teams. Pull to refresh or open Home tab first.")
                        .font(.system(size: 15))
                        .foregroundStyle(Color.bfGrayText)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredTeams) { team in
                            Button {
                                onSelect(team)
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(team.name)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundStyle(Color.bfTextPrimary)
                                    if let city = team.city, !city.isEmpty {
                                        Text(city)
                                            .font(.system(size: 12))
                                            .foregroundStyle(Color.bfGrayText)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search team name, city, division")
                }
            }
            .navigationTitle("Link to Team")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .task {
                await TeamsListViewModel.shared.loadTeams()
                teams = TeamsListViewModel.shared.teams
                loading = false
            }
        }
    }
}

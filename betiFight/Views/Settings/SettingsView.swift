import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @State private var showClearAlert = false
    @ObservedObject private var bfPhotoManager = BetiFightProfilePhotoManager.shared
    @State private var bfShowPhotoSourceDialog = false
    @State private var bfShowImagePicker = false
    @State private var bfImagePickerSource: UIImagePickerController.SourceType = .photoLibrary

    var body: some View {
        NavigationStack {
            ZStack {
                CustomBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 16) {
                        profilePhotoSection
                        preferencesSection
                        dataSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.bfBackground.opacity(0.95), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .preferredColorScheme(.dark)
            .alert("Clear All Data", isPresented: $showClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    viewModel.clearAllData()
                    BetiFightHapticManager.shared.notification(type: .success)
                }
            } message: {
                Text("All favorites, watched items, and preferences will be removed.")
            }
            .sheet(isPresented: $bfShowImagePicker) {
                BetiFightImagePicker(bfSourceType: bfImagePickerSource) { image in
                    bfPhotoManager.bfSavePhoto(image)
                }
            }
            .confirmationDialog("Profile Photo", isPresented: $bfShowPhotoSourceDialog) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Camera") {
                        BetiFightPhotoPermission.bfRequestCameraAccess { granted in
                            if granted {
                                bfImagePickerSource = .camera
                                bfShowImagePicker = true
                            }
                        }
                    }
                }
                if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
                    Button("Photo Library") {
                        BetiFightPhotoPermission.bfRequestPhotoLibraryAccess { granted in
                            if granted {
                                bfImagePickerSource = .photoLibrary
                                bfShowImagePicker = true
                            }
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Choose a source for your profile photo.")
            }
        }
    }

    private var profilePhotoSection: some View {
        SettingsSectionCard(header: "Profile Photo") {
            VStack(spacing: 16) {
                ZStack {
                    if let bfImage = bfPhotoManager.bfProfilePhoto {
                        Image(uiImage: bfImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.bfPrimaryGreen.opacity(0.2))
                            .frame(width: 80, height: 80)
                        Image(systemName: "person.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.bfPrimaryGreen.opacity(0.7))
                    }
                }
                HStack(spacing: 12) {
                    Button {
                        bfShowPhotoSourceDialog = true
                    } label: {
                        Text("Change Photo")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(Color.bfPrimaryGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    if bfPhotoManager.bfProfilePhoto != nil {
                        Button {
                            bfPhotoManager.bfDeletePhoto()
                        } label: {
                            Text("Remove")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.bfError)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.vertical, 8)
        }
    }

    private var preferencesSection: some View {
        SettingsSectionCard(header: "Preferences") {
            HStack(spacing: 14) {
                SettingsIconBox(systemName: "hand.tap.fill", color: Color.bfPrimaryGreen)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Haptic Feedback")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.bfTextPrimary)
                    Text("Vibration on interactions")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.bfGrayText)
                }
                Spacer()
                Toggle("", isOn: $viewModel.hapticEnabled)
                    .tint(Color.bfPrimaryGreen)
                    .labelsHidden()
            }
            .padding(.vertical, 6)
        }
    }

    private var dataSection: some View {
        SettingsSectionCard(header: "Data") {
            Button {
                showClearAlert = true
            } label: {
                HStack(spacing: 14) {
                    SettingsIconBox(systemName: "trash.fill", color: Color.bfError)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Clear All Data")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Color.bfError)
                        Text("Remove favorites & history")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.bfGrayText)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.bfGrayText.opacity(0.6))
                }
                .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
        }
    }
}

struct SettingsSectionCard<Content: View>: View {
    let header: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(header.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.bfGrayText)
                .tracking(0.8)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.bfBackgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)
            )
        }
    }
}

struct SettingsIconBox: View {
    let systemName: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(color.opacity(0.18))
                .frame(width: 36, height: 36)
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(color)
        }
    }
}

struct SettingsInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.bfTextPrimary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(Color.bfGrayText)
        }
        .padding(.vertical, 10)
    }
}

struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String?
    let trailing: () -> Content
    var action: (() -> Void)? = nil

    init(
        icon: String,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: @escaping () -> Content,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
        self.action = action
    }

    var body: some View {
        Button(action: { action?() }) {
            HStack(spacing: 14) {
                SettingsIconBox(systemName: icon, color: Color.bfPrimaryGreen)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.bfTextPrimary)
                        .lineLimit(1)
                    if let sub = subtitle {
                        Text(sub)
                            .font(.system(size: 12))
                            .foregroundStyle(Color.bfGrayText)
                            .lineLimit(2)
                    }
                }
                Spacer()
                trailing()
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
    }
}

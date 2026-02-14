//
//  EditProfileView.swift
//  SwapCloset
//

import SwiftUI

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService
    
    @State private var displayName: String = ""
    @State private var username: String = ""
    @State private var location: String = ""
    @State private var selectedImage: UIImage?
    @State private var showingImageSource = false
    @State private var showingImagePicker = false
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var isSaving = false
    @State private var errorMessage: String?
    
    private var currentUser: UserProfile { appState.currentUser }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        Button(action: { showingImageSource = true }) {
                            if let image = selectedImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else if let urlString = currentUser.avatarImageURL, let url = URL(string: urlString) {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .success(let img): img.resizable().scaledToFill()
                                    default: avatarPlaceholder
                                    }
                                }
                                .id(urlString)
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                            } else {
                                avatarPlaceholder
                            }
                        }
                        .overlay(
                            Circle()
                                .stroke(Theme.accent, lineWidth: 2)
                                .frame(width: 100, height: 100)
                        )
                        Text("Tap to change photo")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.textSecondary)
                        
                        VStack(spacing: 16) {
                            TextField("Display name", text: $displayName)
                                .textContentType(.name)
                                .font(.system(size: 16))
                                .foregroundColor(Theme.textPrimary)
                                .padding(14)
                                .background(Theme.inputBackground)
                                .cornerRadius(12)
                            
                            TextField("Username", text: $username)
                                .textContentType(.username)
                                .autocapitalization(.none)
                                .font(.system(size: 16))
                                .foregroundColor(Theme.textPrimary)
                                .padding(14)
                                .background(Theme.inputBackground)
                                .cornerRadius(12)
                            
                            TextField("Location (optional)", text: $location)
                                .textContentType(.addressCity)
                                .font(.system(size: 16))
                                .foregroundColor(Theme.textPrimary)
                                .padding(14)
                                .background(Theme.inputBackground)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 24)
                        
                        if let err = errorMessage {
                            Text(err)
                                .font(.system(size: 13))
                                .foregroundColor(Theme.destructive)
                        }
                        
                        Button(action: save) {
                            HStack {
                                if isSaving {
                                    ProgressView()
                                        .tint(Theme.background)
                                } else {
                                    Text("Save")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(Theme.background)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent)
                            .cornerRadius(14)
                        }
                        .disabled(isSaving || displayName.isEmpty || username.isEmpty)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    }
                    .padding(.vertical, 24)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accent)
                }
            }
            .onAppear {
                displayName = currentUser.displayName
                username = currentUser.username
                location = currentUser.location ?? ""
            }
            .confirmationDialog("Profile photo", isPresented: $showingImageSource) {
                Button("Camera") {
                    imagePickerSource = .camera
                    showingImagePicker = true
                }
                Button("Photo Library") {
                    imagePickerSource = .photoLibrary
                    showingImagePicker = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Choose a source for your profile photo.")
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: imagePickerSource)
            }
        }
    }
    
    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(Theme.card)
                .frame(width: 100, height: 100)
            Text(currentUser.avatarInitials.isEmpty ? "?" : currentUser.avatarInitials)
                .font(.system(size: 40, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
        }
    }
    
    private func save() {
        guard let uid = auth.currentUserId else { return }
        errorMessage = nil
        isSaving = true
        
        Task {
            defer { Task { @MainActor in isSaving = false } }
            var avatarURLToSave: String? = nil
            if let image = selectedImage, let data = image.jpegData(compressionQuality: 0.7) {
                do {
                    avatarURLToSave = try await BackendService.shared.uploadProfileImage(userId: uid, imageData: data)
                } catch {
                    await MainActor.run {
                        let msg = error.localizedDescription
                        if msg.lowercased().contains("permission") || msg.lowercased().contains("not authorized") {
                            errorMessage = "Photo upload denied. In Firebase Console → Storage → Rules, add a rule for profiles/ (see FIREBASE_SETUP.md)."
                        } else {
                            errorMessage = "Photo upload failed: \(msg)"
                        }
                    }
                }
            }
            let finalAvatarURL: String? = avatarURLToSave ?? (selectedImage == nil ? currentUser.avatarImageURL : nil)
            do {
                try await BackendService.shared.updateUserProfile(
                    userId: uid,
                    username: username,
                    displayName: displayName,
                    avatarURL: finalAvatarURL,
                    location: location.isEmpty ? nil : location
                )
                await MainActor.run {
                    appState.updateCurrentUser(displayName: displayName, username: username, location: location.isEmpty ? nil : location, avatarImageURL: finalAvatarURL)
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    let msg = error.localizedDescription
                    if msg.contains("Object") || msg.contains("does not exist") {
                        errorMessage = "Could not save. Check your connection and try again."
                    } else if msg.lowercased().contains("permission") || msg.lowercased().contains("not authorized") {
                        errorMessage = "Save denied. Check Firebase Console → Firestore and Storage rules (see FIREBASE_SETUP.md)."
                    } else {
                        errorMessage = msg
                    }
                }
            }
        }
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AppState())
        .environmentObject(AuthService.shared)
}

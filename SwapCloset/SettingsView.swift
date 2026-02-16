//
//  SettingsView.swift
//  SwapCloset
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService
    @State private var showingEditProfile = false
    @AppStorage("closetPrivacy") private var closetPrivacy = "Public"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Button(action: { showingEditProfile = true }) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(Theme.accent)
                                .frame(width: 28)
                            Text("Edit Profile")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(Theme.textTertiary)
                        }
                        .foregroundColor(Theme.textPrimary)
                    }
                    .listRowBackground(Theme.card)
                    
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundColor(Theme.accent)
                            .frame(width: 28)
                        Text("Closet Privacy")
                        Spacer()
                        Text(closetPrivacy)
                            .foregroundColor(Theme.textSecondary)
                    }
                    .listRowBackground(Theme.card)
                    .foregroundColor(Theme.textPrimary)
                    
                    HStack {
                        Image(systemName: "key.fill")
                            .foregroundColor(Theme.accent)
                            .frame(width: 28)
                        Text("Permissions")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(Theme.textTertiary)
                    }
                    .listRowBackground(Theme.card)
                    .foregroundColor(Theme.textPrimary)
                    
                    Toggle(isOn: $notificationsEnabled) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(Theme.accent)
                                .frame(width: 28)
                            Text("Notifications")
                        }
                        .foregroundColor(Theme.textPrimary)
                    }
                    .tint(Theme.accent)
                    .listRowBackground(Theme.card)
                } header: {
                    Text("Account").foregroundColor(Theme.textSecondary)
                }
                
                Section {
                    if let url = AppConfig.termsOfServiceURL {
                        Link(destination: url) {
                            settingsRow(icon: "doc.text", title: "Terms of Service")
                        }
                        .listRowBackground(Theme.card)
                        .foregroundColor(Theme.textPrimary)
                    }
                    if let url = AppConfig.privacyPolicyURL {
                        Link(destination: url) {
                            settingsRow(icon: "hand.raised", title: "Privacy Policy")
                        }
                        .listRowBackground(Theme.card)
                        .foregroundColor(Theme.textPrimary)
                    }
                    
                    Button(action: {}) {
                        settingsRow(icon: "envelope", title: "Give us Feedback")
                    }
                    .listRowBackground(Theme.card)
                    
                    Button(role: .destructive, action: {}) {
                        settingsRow(icon: "trash", title: "Delete your account")
                            .foregroundColor(Theme.destructive)
                    }
                    .listRowBackground(Theme.card)
                } header: {
                    Text("Support").foregroundColor(Theme.textSecondary)
                }
                
                Section {
                    Button(action: signOut) {
                        Text("Sign Out")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.destructive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView()
                    .environmentObject(appState)
                    .environmentObject(auth)
            }
        }
    }
    
    private func signOut() {
        Task {
            do {
                try await auth.signOut()
                await MainActor.run { dismiss() }
            } catch {
                // Could show error
            }
        }
    }
    
    private func settingsRow(icon: String, title: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Theme.accent)
                .frame(width: 28)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Theme.textTertiary)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .environmentObject(AuthService.shared)
}

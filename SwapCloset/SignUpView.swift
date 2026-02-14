//
//  SignUpView.swift
//  SwapCloset
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var auth: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var username = ""
    @State private var displayName = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textPrimary)
                            .padding(14)
                            .background(Theme.inputBackground)
                            .cornerRadius(12)
                        
                        SecureField("Password", text: $password)
                            .textContentType(.newPassword)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textPrimary)
                            .padding(14)
                            .background(Theme.inputBackground)
                            .cornerRadius(12)
                        
                        SecureField("Confirm password", text: $confirmPassword)
                            .textContentType(.newPassword)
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
                        
                        TextField("Display name", text: $displayName)
                            .font(.system(size: 16))
                            .foregroundColor(Theme.textPrimary)
                            .padding(14)
                            .background(Theme.inputBackground)
                            .cornerRadius(12)
                        
                        if let err = auth.errorMessage {
                            Text(err)
                                .font(.system(size: 13))
                                .foregroundColor(Theme.destructive)
                        }
                        
                        Button(action: signUp) {
                            HStack {
                                if auth.isLoading {
                                    ProgressView()
                                        .tint(Theme.background)
                                } else {
                                    Text("Create account")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(Theme.background)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent)
                            .cornerRadius(14)
                        }
                        .disabled(auth.isLoading || !isValid)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Sign up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accent)
                }
            }
        }
    }
    
    private var isValid: Bool {
        !email.isEmpty && password.count >= 6 && password == confirmPassword && !username.isEmpty
    }
    
    private func signUp() {
        Task {
            do {
                try await auth.signUp(email: email, password: password)
                if let uid = auth.currentUserId {
                    try await BackendService.shared.createUserIfNeeded(
                        userId: uid,
                        email: email,
                        username: username.isEmpty ? email.components(separatedBy: "@").first ?? "user" : username,
                        displayName: displayName.isEmpty ? username : displayName
                    )
                }
                await MainActor.run { dismiss() }
            } catch {
                auth.setErrorMessage(from: error)
            }
        }
    }
}

#Preview {
    SignUpView()
        .environmentObject(AuthService.shared)
}

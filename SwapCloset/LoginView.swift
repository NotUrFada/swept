//
//  LoginView.swift
//  SwapCloset
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false
    @State private var showingReset = false
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 8) {
                        Image("Logo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80, height: 80)
                        Text("SwapCloset")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                        Text("Sign in to your account")
                            .font(.system(size: 15))
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(.top, 48)
                    
                    VStack(spacing: 16) {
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
                            .textContentType(.password)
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
                        
                        Button(action: signIn) {
                            HStack {
                                if auth.isLoading {
                                    ProgressView()
                                        .tint(Theme.background)
                                } else {
                                    Text("Sign In")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(Theme.background)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent)
                            .cornerRadius(14)
                        }
                        .disabled(auth.isLoading || email.isEmpty || password.isEmpty)
                        
                        Button("Forgot password?") {
                            showingReset = true
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Theme.accent)
                    }
                    .padding(.horizontal, 24)
                    
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .foregroundColor(Theme.textSecondary)
                        Button("Sign up") {
                            showingSignUp = true
                        }
                        .foregroundColor(Theme.accent)
                    }
                    .font(.system(size: 15))
                    .padding(.top, 16)
                }
            }
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
                .environmentObject(auth)
        }
        .sheet(isPresented: $showingReset) {
            ResetPasswordView()
                .environmentObject(auth)
        }
    }
    
    private func signIn() {
        Task {
            do {
                try await auth.signIn(email: email, password: password)
            } catch {
                auth.setErrorMessage(from: error)
            }
        }
    }
}

struct ResetPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var auth: AuthService
    @State private var email = ""
    @State private var sent = false
    @State private var error: String?
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .font(.system(size: 16))
                        .foregroundColor(Theme.textPrimary)
                        .padding(14)
                        .background(Theme.inputBackground)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                    if let e = error {
                        Text(e).font(.system(size: 13)).foregroundColor(Theme.destructive)
                    }
                    if sent {
                        Text("Check your email for the reset link.")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.accent)
                    }
                    Button(sent ? "Done" : "Send reset link") {
                        if sent { dismiss() }
                        else { sendReset() }
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent)
                    .cornerRadius(14)
                    .padding(.horizontal, 24)
                }
            }
            .navigationTitle("Reset password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(Theme.accent)
                }
            }
        }
    }
    
    private func sendReset() {
        Task {
            do {
                try await auth.resetPassword(email: email)
                await MainActor.run { sent = true; error = nil }
            } catch let err {
                await MainActor.run { error = err.localizedDescription }
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService.shared)
}

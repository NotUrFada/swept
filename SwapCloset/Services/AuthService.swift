//
//  AuthService.swift
//  SwapCloset
//

import Foundation
import SwiftUI

// Add Firebase SDK via Xcode: File > Add Package Dependencies > https://github.com/firebase/firebase-ios-sdk
// Then add FirebaseAuth to your target.
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

final class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUserId: String?
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    /// Call this from the UI when sign-in/sign-up throws to show a user-friendly message.
    func setErrorMessage(from error: Error) {
        let message = Self.userFriendlyMessage(for: error)
        DispatchQueue.main.async { [weak self] in
            self?.errorMessage = message
        }
    }
    
    /// Converts Firebase (and other) errors into a short, user-visible message.
    static func userFriendlyMessage(for error: Error) -> String {
        let ns = error as NSError
        // Use underlying error description if present (often more specific)
        if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
            let underlyingDesc = underlying.localizedDescription
            if !underlyingDesc.isEmpty, !underlyingDesc.lowercased().contains("internal error") {
                return underlyingDesc
            }
        }
        if let reason = ns.localizedFailureReason, !reason.isEmpty {
            return reason
        }
        let desc = ns.localizedDescription
        // Map generic Firebase "internal error" to actionable hint
        if desc.lowercased().contains("internal error") {
            return "Sign-in failed. In Firebase Console go to Authentication → Sign-in method and turn on \"Email/Password\"."
        }
        return desc
    }
    
    private init() {
        #if canImport(FirebaseAuth)
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.currentUserId = user?.uid
                self?.isLoggedIn = user != nil
            }
        }
        #else
        currentUserId = UserDefaults.standard.string(forKey: "dev_user_id")
        isLoggedIn = currentUserId != nil
        #endif
    }
    
    func signUp(email: String, password: String) async throws {
        errorMessage = nil
        isLoading = true
        defer { DispatchQueue.main.async { [weak self] in self?.isLoading = false } }
        
        #if canImport(FirebaseAuth)
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        await MainActor.run { currentUserId = result.user.uid }
        #else
        let devId = UUID().uuidString
        UserDefaults.standard.set(devId, forKey: "dev_user_id")
        await MainActor.run { currentUserId = devId; isLoggedIn = true }
        #endif
    }
    
    func signIn(email: String, password: String) async throws {
        errorMessage = nil
        isLoading = true
        defer { DispatchQueue.main.async { [weak self] in self?.isLoading = false } }
        
        #if canImport(FirebaseAuth)
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        await MainActor.run { currentUserId = result.user.uid }
        #else
        if let devId = UserDefaults.standard.string(forKey: "dev_user_id") {
            await MainActor.run { currentUserId = devId; isLoggedIn = true }
        } else {
            let devId = UUID().uuidString
            UserDefaults.standard.set(devId, forKey: "dev_user_id")
            await MainActor.run { currentUserId = devId; isLoggedIn = true }
        }
        #endif
    }
    
    func signOut() throws {
        #if canImport(FirebaseAuth)
        try Auth.auth().signOut()
        #endif
        UserDefaults.standard.removeObject(forKey: "dev_user_id")
        currentUserId = nil
        isLoggedIn = false
    }
    
    func resetPassword(email: String) async throws {
        #if canImport(FirebaseAuth)
        try await Auth.auth().sendPasswordReset(withEmail: email)
        #endif
    }
}

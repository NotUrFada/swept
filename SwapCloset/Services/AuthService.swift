//
//  AuthService.swift
//  SwapCloset
//
//  Uses Supabase Auth. Configure SupabaseConfig with your project URL and anon key.
//

import Foundation
import SwiftUI
import Supabase

final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUserId: String?
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let client = SupabaseConfig.client
    private var authTask: Task<Void, Never>?

    func setErrorMessage(from error: Error) {
        let message = Self.userFriendlyMessage(for: error)
        DispatchQueue.main.async { [weak self] in
            self?.errorMessage = message
        }
    }

    static func userFriendlyMessage(for error: Error) -> String {
        let ns = error as NSError
        if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError,
           !underlying.localizedDescription.isEmpty {
            return underlying.localizedDescription
        }
        if let reason = ns.localizedFailureReason, !reason.isEmpty { return reason }
        let desc = ns.localizedDescription
        if desc.lowercased().contains("invalid login") {
            return "Invalid email or password."
        }
        if desc.lowercased().contains("already registered") {
            return "An account with this email already exists. Try signing in."
        }
        return desc
    }

    private init() {
        authTask = Task { [weak self] in
            guard let self else { return }
            for await (_, session) in await client.auth.authStateChanges {
                await MainActor.run {
                    self.currentUserId = session?.user.id.uuidString
                    self.isLoggedIn = session != nil
                }
            }
        }
    }

    deinit {
        authTask?.cancel()
    }

    func signUp(email: String, password: String) async throws {
        errorMessage = nil
        isLoading = true
        defer { DispatchQueue.main.async { [weak self] in self?.isLoading = false } }
        _ = try await client.auth.signUp(email: email, password: password)
        if let session = try? await client.auth.session {
            await MainActor.run { currentUserId = session.user.id.uuidString; isLoggedIn = true }
        }
    }

    func signIn(email: String, password: String) async throws {
        errorMessage = nil
        isLoading = true
        defer { DispatchQueue.main.async { [weak self] in self?.isLoading = false } }
        _ = try await client.auth.signIn(email: email, password: password)
        await MainActor.run {
            currentUserId = (try? await client.auth.session)?.user.id.uuidString
            isLoggedIn = currentUserId != nil
        }
    }

    func signOut() async throws {
        try await client.auth.signOut()
        await MainActor.run {
            currentUserId = nil
            isLoggedIn = false
        }
    }

    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }
}

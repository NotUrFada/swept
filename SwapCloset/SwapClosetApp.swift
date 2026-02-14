//
//  SwapClosetApp.swift
//  SwapCloset
//

import SwiftUI

@main
struct SwapClosetApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var appState = AppState()
    @StateObject private var authService = AuthService.shared
    var body: some Scene {
        WindowGroup {
            Group {
                if !authService.isLoggedIn {
                    LoginView()
                        .environmentObject(authService)
                } else if !appState.hasCompletedOnboarding {
                    OnboardingView()
                        .environmentObject(appState)
                        .environmentObject(authService)
                } else {
                    ContentView()
                        .environmentObject(appState)
                        .environmentObject(authService)
                }
            }
            .environmentObject(appState)
            .preferredColorScheme(.dark)
            .onChange(of: authService.currentUserId) { _, newId in
                if let id = newId {
                    appState.setCurrentUserId(id)
                    Task { await appState.loadFromBackend() }
                } else {
                    appState.clearForSignOut()
                }
            }
            .onAppear {
                if authService.isLoggedIn, let id = authService.currentUserId {
                    appState.setCurrentUserId(id)
                    Task { await appState.loadFromBackend() }
                }
            }
        }
    }
}

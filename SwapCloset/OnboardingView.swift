//
//  OnboardingView.swift
//  SwapCloset
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService
    @State private var currentPage = 0
    @State private var selectedStyle: String?
    
    private let styleOptions = ["Minimalist", "Streetwear", "Vintage", "High Fashion", "Casual", "Preppy"]
    
    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                welcomePage
                    .tag(0)
                
                stylePage
                    .tag(1)
                
                closetPage
                    .tag(2)
                
                readyPage
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
    }
    
    private var welcomePage: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "tshirt.fill")
                .font(.system(size: 72))
                .foregroundStyle(Theme.accent)
            
            VStack(spacing: 12) {
                Text("SwapCloset")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Trade pieces from your closet.\nNo money—just ship.")
                    .font(.system(size: 17))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            
            Spacer()
            
            Button(action: { withAnimation { currentPage = 1 } }) {
                Text("Get Started")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
    
    private var stylePage: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text("What style fits you?")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Pick one or skip—you can change this later.")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.textSecondary)
            }
            .padding(.top, 48)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(styleOptions, id: \.self) { style in
                    Button(action: { selectedStyle = style }) {
                        Text(style)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(selectedStyle == style ? Theme.background : Theme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(selectedStyle == style ? Theme.accent : Theme.card)
                            .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            Button(action: { withAnimation { currentPage = 2 } }) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
    
    private var closetPage: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "camera.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.accent)
            
            VStack(spacing: 12) {
                Text("Add your closet")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Take photos of your pieces or upload from your library. Your closet, your rules.")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            Button(action: { withAnimation { currentPage = 3 } }) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
    
    private var readyPage: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Theme.accentMuted)
                    .frame(width: 120, height: 120)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(Theme.accent)
            }
            
            VStack(spacing: 12) {
                Text("You're all set")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
                
                Text("Welcome to SwapCloset.\nTap below to open your closet.")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            Button(action: finishOnboarding) {
                Text("Enter SwapCloset")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent)
                    .cornerRadius(14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
    
    private func finishOnboarding() {
        appState.setOnboardingCompleted()
        Task {
            if let uid = auth.currentUserId {
                try? await BackendService.shared.setOnboardingCompleted(userId: uid)
            }
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
        .environmentObject(AuthService.shared)
}

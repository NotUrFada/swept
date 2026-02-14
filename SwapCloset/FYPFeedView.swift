//
//  FYPFeedView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

private func closetItemPlaceholder() -> ClosetItem {
    ClosetItem(
        title: "No items yet",
        brand: nil,
        size: nil,
        condition: "-",
        category: "-",
        estimatedValue: 0,
        images: [],
        description: nil,
        isAvailable: false
    )
}

struct FYPFeedView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService
    @State private var users: [UserProfile] = []
    @State private var isLoading = true
    @State private var showingProfile = false
    @State private var selectedUser: UserProfile?
    
    var body: some View {
        Group {
            if isLoading && users.isEmpty {
                ProgressView()
                    .tint(Theme.accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if users.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Theme.textTertiary)
                    Text("No closets to show yet")
                        .font(.system(size: 17))
                        .foregroundColor(Theme.textSecondary)
                    Text("Be the first to add items and invite friends.")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(users), id: \.id) { user in
                            FeedCardView(
                                user: user,
                                item: user.closetItems.first ?? closetItemPlaceholder(),
                                onProfileTap: {
                                    selectedUser = user
                                    showingProfile = true
                                }
                            )
                            .frame(height: 420)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .task { await loadDiscoverUsers() }
        .sheet(isPresented: $showingProfile) {
            if let user = selectedUser {
                ProfileView(user: user)
                    .environmentObject(appState)
            }
        }
    }
    
    private func loadDiscoverUsers() async {
        isLoading = true
        defer { isLoading = false }
        let myId = auth.currentUserId ?? appState.signedInUserId
        do {
            let dtos = try await BackendService.shared.fetchDiscoverUsers(limit: 25)
            var list: [UserProfile] = []
            for dto in dtos where dto.userId != myId {
                let items = (try? await BackendService.shared.fetchClosetItems(userId: dto.userId)) ?? []
                let closetItems: [ClosetItem] = items.map { dto in
                    ClosetItem(
                        title: dto.title,
                        brand: dto.brand,
                        size: dto.size,
                        condition: dto.condition,
                        category: dto.category,
                        estimatedValue: dto.estimatedValue,
                        images: dto.imageURL.map { [$0] } ?? [],
                        description: dto.description,
                        isAvailable: dto.isAvailable
                    )
                }
                let profile = UserProfile(
                    backendUserId: dto.userId,
                    username: dto.username,
                    displayName: dto.displayName,
                    avatarInitials: String(dto.displayName.prefix(2)).uppercased(),
                    avatarColor: dto.avatarColor,
                    avatarImageURL: dto.avatarURL,
                    isVerified: false,
                    closetItems: closetItems,
                    location: dto.location
                )
                list.append(profile)
            }
            // If backend returns no users, show dummy data so feed is never empty
            if list.isEmpty {
                list = UserProfile.sampleUsers
            }
            await MainActor.run { users = list }
        } catch {
            // On error, show dummy data
            await MainActor.run { users = UserProfile.sampleUsers }
        }
    }
}

struct FeedCardView: View {
    let user: UserProfile
    let item: ClosetItem
    let onProfileTap: () -> Void
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 0)
                .fill(
                    LinearGradient(
                        colors: [Theme.backgroundSecondary, Theme.card],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 64))
                        .foregroundColor(Theme.placeholder)
                )
            
            VStack {
                Spacer()
                
                // Bottom info overlay
                VStack(alignment: .leading, spacing: 12) {
                    // User info
                    HStack(spacing: 12) {
                        Button(action: onProfileTap) {
                            ZStack {
                                Circle()
                                    .fill(avatarBackgroundColor)
                                    .frame(width: 48, height: 48)
                                
                                Text(user.avatarInitials)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(avatarForegroundColor)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(user.username)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                
                                if user.isVerified {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.accent)
                                }
                            }
                            
                            Text(user.formattedClosetValue + " closet")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        Button(action: onProfileTap) {
                            Text("View Closet")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(20)
                        }
                    }
                    
                    // Item info
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.title)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        HStack(spacing: 16) {
                            if let size = item.size {
                                Label(size, systemImage: "tag")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            
                            Label(item.condition, systemImage: "star.fill")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                }
                .padding(20)
                .background(
                    LinearGradient(
                        colors: [Color.black.opacity(0.6), Color.clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
            }
        }
        .ignoresSafeArea()
    }
    
    private var avatarBackgroundColor: Color {
        switch user.avatarColor {
        case "blue":
            return Color(hex: "1E3A5F")
        case "purple":
            return Color(hex: "3D2C5F")
        default:
            return Theme.card
        }
    }
    
    private var avatarForegroundColor: Color {
        switch user.avatarColor {
        case "blue":
            return Color(hex: "7DD3FC")
        case "purple":
            return Color(hex: "C4B5FD")
        default:
            return Theme.textSecondary
        }
    }
}

#Preview {
    FYPFeedView()
        .environmentObject(AppState())
        .environmentObject(AuthService.shared)
}

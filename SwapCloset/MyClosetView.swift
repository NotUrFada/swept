//
//  MyClosetView.swift
//  SwapCloset
//

import SwiftUI

struct MyClosetView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService
    @State private var selectedItem: ClosetItem?
    @State private var showingAddItem = false
    @State private var showingSettings = false
    
    private var myProfile: UserProfile {
        appState.currentUser
    }
    
    private var displayItems: [ClosetItem] {
        appState.myClosetItems
    }
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                ScrollView {
                    VStack(spacing: 0) {
                        headerSection
                        itemsGrid
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
                .navigationTitle("My Closet")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Theme.background, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingSettings = true }) {
                            Image(systemName: "gearshape")
                                .foregroundColor(Theme.textPrimary)
                        }
                    }
                }
                .sheet(item: $selectedItem) { item in
                    ItemDetailView(item: item, user: myProfile, imageData: appState.imageData(for: item.id))
                        .environmentObject(appState)
                }
                .sheet(isPresented: $showingAddItem) {
                    AddClosetItemView()
                        .environmentObject(appState)
                }
                .sheet(isPresented: $showingSettings) {
                    SettingsView()
                        .environmentObject(appState)
                        .environmentObject(auth)
                }
                
                // FAB - Add piece
                Button(action: { showingAddItem = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(Theme.background)
                        .frame(width: 56, height: 56)
                        .background(Theme.accent)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(24)
            }
        }
        .navigationViewStyle(.stack)
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            avatarView
            
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    Text(displayNameOrFallback)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Theme.textPrimary)
                    if myProfile.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 18))
                            .foregroundColor(Theme.accent)
                    }
                }
                if let location = myProfile.location, !location.isEmpty {
                    Text(location)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            
            VStack(spacing: 4) {
                Text("Closet Value")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
                Text(formattedTotalValue)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Theme.textPrimary)
            }
            .padding(.top, 8)
        }
        .padding(.top, 24)
        .padding(.bottom, 32)
    }
    
    @ViewBuilder
    private var avatarView: some View {
        if let urlString = myProfile.avatarImageURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure, .empty:
                    avatarPlaceholder
                @unknown default:
                    avatarPlaceholder
                }
            }
            .id(urlString)
            .frame(width: 80, height: 80)
            .clipShape(Circle())
        } else {
            avatarPlaceholder
        }
    }
    
    private var avatarPlaceholder: some View {
        ZStack {
            Circle()
                .fill(Theme.card)
                .frame(width: 80, height: 80)
            Text(avatarPlaceholderText)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
        }
    }
    
    private var avatarPlaceholderText: String {
        if !myProfile.avatarInitials.isEmpty { return myProfile.avatarInitials }
        let name = displayNameOrFallback
        return name.isEmpty ? "?" : String(name.prefix(1)).uppercased()
    }
    
    private var displayNameOrFallback: String {
        if !myProfile.displayName.isEmpty { return myProfile.displayName }
        if !myProfile.username.isEmpty { return myProfile.username }
        return "Your Closet"
    }
    
    private var formattedTotalValue: String {
        let total = displayItems.reduce(0) { $0 + $1.estimatedValue }
        if total >= 1000 { return String(format: "$%.1fk", total / 1000) }
        return String(format: "$%.0f", total)
    }
    
    private var itemsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(displayItems) { item in
                ClosetItemCard(item: item, imageData: appState.imageData(for: item.id)) {
                    selectedItem = item
                }
                .frame(maxWidth: .infinity)
                .clipped()
            }
        }
        .padding(16)
        .padding(.bottom, 100)
    }
}

#Preview {
    MyClosetView()
        .environmentObject(AppState())
}

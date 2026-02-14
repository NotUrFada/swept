//
//  ProfileView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct ProfileView: View {
    let user: UserProfile
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @State private var selectedItem: ClosetItem?
    @State private var showingTradeProposal = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 16) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(avatarBackgroundColor)
                                .frame(width: 80, height: 80)
                            
                            Text(user.avatarInitials)
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundColor(avatarForegroundColor)
                        }
                        
                        // User info
                        VStack(spacing: 4) {
                            HStack(spacing: 6) {
                                Text(user.username)
                                    .font(.system(size: 22, weight: .bold))
                                
                                if user.isVerified {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(Theme.accent)
                                }
                            }
                            
                            if let location = user.location {
                                Text(location)
                                    .font(.system(size: 14))
                                    .foregroundColor(Theme.textSecondary)
                            }
                        }
                        
                        VStack(spacing: 4) {
                            Text("Closet Value")
                                .font(.system(size: 13))
                                .foregroundColor(Theme.textSecondary)
                            Text(user.formattedClosetValue)
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(Theme.textPrimary)
                        }
                        .padding(.top, 8)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                    
                    Divider()
                        .background(Theme.divider)
                    
                    // Closet items grid
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        ForEach(user.closetItems) { item in
                            ClosetItemCard(item: item) {
                                selectedItem = item
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.textPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingTradeProposal = true }) {
                        Text("Propose Trade")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.background)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Theme.accent)
                            .cornerRadius(8)
                    }
                }
            }
        }
        .background(Theme.background)
        .sheet(item: $selectedItem) { item in
            ItemDetailView(item: item, user: user)
                .environmentObject(appState)
        }
        .sheet(isPresented: $showingTradeProposal) {
            TradeProposalView(fromUser: appState.currentUser, toUser: user)
                .environmentObject(appState)
        }
    }
    
    private var avatarBackgroundColor: Color {
        switch user.avatarColor {
        case "blue": return Color(hex: "1E3A5F")
        case "purple": return Color(hex: "3D2C5F")
        default: return Theme.card
        }
    }
    private var avatarForegroundColor: Color {
        switch user.avatarColor {
        case "blue": return Color(hex: "7DD3FC")
        case "purple": return Color(hex: "C4B5FD")
        default: return Theme.textSecondary
        }
    }
}


#Preview {
    ProfileView(user: UserProfile.sampleUsers[0])
        .environmentObject(AppState())
}

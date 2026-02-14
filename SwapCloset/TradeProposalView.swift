//
//  TradeProposalView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct TradeProposalView: View {
    let fromUser: UserProfile
    let toUser: UserProfile
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @State private var selectedMyItems: Set<UUID> = []
    @State private var selectedTheirItems: Set<UUID> = []
    @State private var showingConfirmation = false
    
    var myItemsTotal: Double {
        fromUser.closetItems
            .filter { selectedMyItems.contains($0.id) }
            .reduce(0) { $0 + $1.estimatedValue }
    }
    
    var theirItemsTotal: Double {
        toUser.closetItems
            .filter { selectedTheirItems.contains($0.id) }
            .reduce(0) { $0 + $1.estimatedValue }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Propose Trade")
                            .font(.system(size: 24, weight: .bold))
                        
                        Text("Select items from both closets")
                            .font(.system(size: 14))
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(.top, 20)
                    
                    // My items section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("My Items")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Spacer()
                            
                            Text(String(format: "$%.0f", myItemsTotal))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Theme.textPrimary)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(fromUser.closetItems) { item in
                                    TradeItemSelector(
                                        item: item,
                                        isSelected: selectedMyItems.contains(item.id)
                                    ) {
                                        if selectedMyItems.contains(item.id) {
                                            selectedMyItems.remove(item.id)
                                        } else {
                                            selectedMyItems.insert(item.id)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Arrow
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 24))
                        .foregroundColor(Theme.textSecondary)
                    
                    // Their items section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("\(toUser.username)'s Items")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Spacer()
                            
                            Text(String(format: "$%.0f", theirItemsTotal))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Theme.textPrimary)
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(toUser.closetItems) { item in
                                    TradeItemSelector(
                                        item: item,
                                        isSelected: selectedTheirItems.contains(item.id)
                                    ) {
                                        if selectedTheirItems.contains(item.id) {
                                            selectedTheirItems.remove(item.id)
                                        } else {
                                            selectedTheirItems.insert(item.id)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Value comparison
                    if !selectedMyItems.isEmpty && !selectedTheirItems.isEmpty {
                        VStack(spacing: 8) {
                            HStack {
                                Text("Value Difference")
                                    .font(.system(size: 14))
                                    .foregroundColor(Theme.textSecondary)
                                
                                Spacer()
                                
                                let difference = abs(myItemsTotal - theirItemsTotal)
                                Text(String(format: "$%.0f", difference))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(difference < 50 ? Theme.accent : Theme.destructive)
                            }
                            
                            if abs(myItemsTotal - theirItemsTotal) > 50 {
                                Text("Consider adjusting items for a fair trade")
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.destructive)
                            }
                        }
                        .padding(16)
                        .background(Theme.backgroundSecondary)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                    }
                    
                    // Submit button
                    Button(action: {
                        showingConfirmation = true
                    }) {
                        Text("Send Trade Proposal")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.background)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                selectedMyItems.isEmpty || selectedTheirItems.isEmpty
                                ? Theme.placeholder
                                : Theme.accent
                            )
                            .cornerRadius(12)
                    }
                    .disabled(selectedMyItems.isEmpty || selectedTheirItems.isEmpty)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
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
            }
            .background(Theme.background)
        }
        .sheet(isPresented: $showingConfirmation) {
            TradeConfirmationView(
                fromUser: fromUser,
                toUser: toUser,
                myItems: fromUser.closetItems.filter { selectedMyItems.contains($0.id) },
                theirItems: toUser.closetItems.filter { selectedTheirItems.contains($0.id) }
            )
            .environmentObject(appState)
        }
    }
}

struct TradeItemSelector: View {
    let item: ClosetItem
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Image
                RoundedRectangle(cornerRadius: 8)
                    .fill(Theme.inputBackground)
                    .frame(width: 120, height: 150)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(Theme.placeholder)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Theme.accent : Color.clear, lineWidth: 3)
                    )
                    .overlay(
                        Group {
                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Theme.background)
                                    .background(Circle().fill(Theme.accent))
                                    .offset(x: 50, y: -65)
                            }
                        }
                    )
                
                // Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(2)
                    
                    Text(String(format: "$%.0f", item.estimatedValue))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
                .frame(width: 120, alignment: .leading)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    TradeProposalView(
        fromUser: UserProfile.sampleUsers[0],
        toUser: UserProfile.sampleUsers[1]
    )
}

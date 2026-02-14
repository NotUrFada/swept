//
//  TradeConfirmationView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct TradeConfirmationView: View {
    let fromUser: UserProfile
    let toUser: UserProfile
    let myItems: [ClosetItem]
    let theirItems: [ClosetItem]
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appState: AppState
    @State private var tradeSubmitted = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    confirmationContent
                }
            }
            .background(Theme.background)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
Image(systemName: "xmark")
                                .foregroundColor(Theme.textPrimary)
                    }
                    .opacity(tradeSubmitted ? 0 : 1)
                    .disabled(tradeSubmitted)
                }
            }
        }
    }
    
    @ViewBuilder
    private var confirmationContent: some View {
        if tradeSubmitted {
            successView
        } else {
            formView
        }
    }
    
    private var successView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.accent)
            
            Text("Trade Proposal Sent!")
                .font(.system(size: 24, weight: .bold))
            
            Text("Your trade will be reviewed by our verification team.")
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: { dismiss() }) {
                Text("Done")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.background)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .padding(.top, 60)
    }
    
    private var formView: some View {
        VStack(spacing: 20) {
            Text("Confirm Trade")
                .font(.system(size: 24, weight: .bold))
            
            VStack(spacing: 12) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.accent)
                
                Text("Verification")
                    .font(.system(size: 16, weight: .semibold))
                
                Text("Both parties will ship items to our verification hub. Items will be inspected before forwarding to you.")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .background(Theme.backgroundSecondary)
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            VStack(spacing: 16) {
                TradeSummaryRow(
                    label: "You're trading",
                    items: myItems,
                    user: fromUser
                )
                
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.textSecondary)
                
                TradeSummaryRow(
                    label: "You're receiving",
                    items: theirItems,
                    user: toUser
                )
            }
            .padding(20)
            .background(Theme.backgroundSecondary)
            .cornerRadius(12)
            .padding(.horizontal, 20)
            
            Button(action: {
                let tradeNumber = String(Int.random(in: 1000...9999))
                let newTrade = TradeProposal(
                    fromUser: fromUser,
                    toUser: toUser,
                    itemsFromMe: myItems,
                    itemsFromThem: theirItems,
                    status: .pending,
                    createdAt: Date(),
                    tradeNumber: tradeNumber
                )
                appState.addTrade(newTrade)
                withAnimation {
                    tradeSubmitted = true
                }
            }) {
                Text("Confirm & Send")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.background)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 20)
    }
}

struct TradeSummaryRow: View {
    let label: String
    let items: [ClosetItem]
    let user: UserProfile
    
    var totalValue: Double {
        items.reduce(0) { $0 + $1.estimatedValue }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(label)
                    .font(.system(size: 14))
                    .foregroundColor(Theme.textSecondary)
                
                Spacer()
                
                Text(String(format: "$%.0f", totalValue))
                    .font(.system(size: 16, weight: .semibold))
            }
            
            ForEach(items) { item in
                HStack {
                    Text(item.title)
                        .font(.system(size: 14))
                    
                    Spacer()
                    
                    Text(String(format: "$%.0f", item.estimatedValue))
                        .font(.system(size: 13))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
}

#Preview {
    TradeConfirmationView(
        fromUser: UserProfile.sampleUsers[0],
        toUser: UserProfile.sampleUsers[1],
        myItems: [ClosetItem.sampleItems[0]],
        theirItems: [ClosetItem.sampleItems[1]]
    )
}

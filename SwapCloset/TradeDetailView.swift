//
//  TradeDetailView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct TradeDetailView: View {
    let trade: TradeProposal
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Trade number and status
                    VStack(spacing: 8) {
                        Text("Trade #\(trade.tradeNumber)")
                            .font(.system(size: 24, weight: .bold))
                        
                        StatusBadge(status: trade.status)
                    }
                    .padding(.top, 20)
                    
                    // Timeline
                    TradeTimelineView(status: trade.status)
                        .padding(.horizontal, 20)
                    
                    Divider()
                        .background(Theme.divider)
                        .padding(.horizontal, 20)
                    
                    // Items summary
                    VStack(spacing: 20) {
                        TradeItemsSection(
                            title: "You're trading",
                            items: trade.itemsFromMe,
                            totalValue: trade.totalValueFromMe
                        )
                        
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 24))
                            .foregroundColor(Theme.textSecondary)
                        
                        TradeItemsSection(
                            title: "You're receiving",
                            items: trade.itemsFromThem,
                            totalValue: trade.totalValueFromThem
                        )
                    }
                    .padding(20)
                    .background(Theme.backgroundSecondary)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                }
            }
            .background(Theme.background)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.textPrimary)
                    }
                }
            }
        }
    }
}

struct TradeTimelineView: View {
    let status: TradeStatus
    
    var timelineSteps: [TradeStatus] {
        [
            .pending,
            .sentForVerification,
            .verificationUnderway,
            .verified,
            .shippedToVerification,
            .verificationReceived,
            .shippedToRecipient,
            .completed
        ]
    }
    
    var currentStepIndex: Int {
        timelineSteps.firstIndex(of: status) ?? 0
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(timelineSteps.enumerated()), id: \.element) { index, step in
                TimelineStepView(
                    step: step,
                    isActive: index <= currentStepIndex,
                    isCompleted: index < currentStepIndex,
                    showLine: index < timelineSteps.count - 1
                )
            }
        }
    }
}

struct TimelineStepView: View {
    let step: TradeStatus
    let isActive: Bool
    let isCompleted: Bool
    let showLine: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(spacing: 0) {
                Circle()
                    .fill(isActive ? Theme.accent : Theme.divider)
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(Theme.accentSecondary, lineWidth: 0)
                            .frame(width: 20, height: 20)
                            .opacity(isActive && !isCompleted ? 0.2 : 0)
                    )
                
                if showLine {
                    Rectangle()
                        .fill(isCompleted ? Theme.accent : Theme.divider)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.top, -2)
                }
            }
            .frame(width: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(step.rawValue)
                    .font(.system(size: 14))
                    .foregroundColor(isActive ? Theme.textPrimary : Theme.textSecondary)
                
                if step == .verificationUnderway {
                    Text("Items being inspected")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .padding(.top, -2)
            
            Spacer()
        }
        .padding(.bottom, showLine ? 24 : 0)
    }
}

struct TradeItemsSection: View {
    let title: String
    let items: [ClosetItem]
    let totalValue: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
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
    TradeDetailView(trade: TradeProposal(
        fromUser: UserProfile.sampleUsers[0],
        toUser: UserProfile.sampleUsers[1],
        itemsFromMe: [ClosetItem.sampleItems[0]],
        itemsFromThem: [ClosetItem.sampleItems[1]],
        status: .verificationUnderway,
        createdAt: Date(),
        tradeNumber: "4092"
    ))
}

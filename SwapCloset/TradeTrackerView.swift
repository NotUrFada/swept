//
//  TradeTrackerView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct TradeTrackerView: View {
    let trade: ActiveTrade
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Active Trade #\(trade.tradeNumber)")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(hex: "9CA3AF"))
                .textCase(.uppercase)
                .tracking(0.5)
            
            VStack(spacing: 0) {
                ForEach(Array(trade.statuses.enumerated()), id: \.element.id) { index, status in
                    TimelineItemView(
                        status: status,
                        isLast: index == trade.statuses.count - 1,
                        lineActive: status.isCompleted || status.isActive
                    )
                }
            }
        }
        .padding(.vertical, 16)
    }
}

struct TimelineItemView: View {
    let status: TradeStatus
    let isLast: Bool
    let lineActive: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Timeline indicator
            VStack(spacing: 0) {
                Circle()
                    .fill(status.isActive || status.isCompleted ? Color(hex: "2ECC71") : Color(hex: "E5E7EB"))
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(Color(hex: "4ADE80"), lineWidth: 0)
                            .frame(width: 20, height: 20)
                            .opacity(status.isActive ? 0.2 : 0)
                    )
                
                if !isLast {
                    Rectangle()
                        .fill(lineActive ? Color(hex: "2ECC71") : Color(hex: "E5E7EB"))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.top, -2)
                }
            }
            .frame(width: 16)
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(status.title)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "111111"))
                    .lineSpacing(4)
                
                Text(status.subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "9CA3AF"))
            }
            .padding(.top, -2)
            
            Spacer()
        }
        .padding(.bottom, isLast ? 0 : 24)
    }
}

#Preview {
    TradeTrackerView(trade: ActiveTrade(
        tradeNumber: "4092",
        statuses: TradeStatus.sampleData
    ))
    .padding()
}

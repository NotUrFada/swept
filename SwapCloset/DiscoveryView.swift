//
//  DiscoveryView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct DiscoveryView: View {
    @State private var searchText = ""
    @State private var activeTrade = ActiveTrade(
        tradeNumber: "4092",
        statuses: TradeStatus.sampleData
    )
    @State private var feedItems = FeedItem.sampleData
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(getCurrentDate())
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "9CA3AF"))
                        
                        Text("Discovery")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(Color(hex: "111111"))
                        
                        Divider()
                            .background(Color(hex: "E5E7EB"))
                            .padding(.vertical, 16)
                        
                        // Search bar
                        HStack {
                            TextField("Find brands, items, or users...", text: $searchText)
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "111111"))
                        }
                        .padding(.bottom, 24)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    
                    // Trade Tracker
                    TradeTrackerView(trade: activeTrade)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 32)
                    
                    Divider()
                        .background(Color(hex: "E5E7EB"))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 32)
                    
                    // Feed Items
                    VStack(spacing: 32) {
                        ForEach(feedItems) { item in
                            FeedItemView(item: item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private func getCurrentDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
}

#Preview {
    DiscoveryView()
}

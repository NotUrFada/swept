//
//  TradesView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct TradesView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    if appState.activeTrades.isEmpty {
                        EmptyTradesView()
                    } else {
                        ForEach(appState.activeTrades) { trade in
                            TradeCardView(trade: trade)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Trades")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .navigationViewStyle(.stack)
    }
}

struct TradeCardView: View {
    let trade: TradeProposal
    @State private var showingDetails = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Trade #\(trade.tradeNumber)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                    Text(trade.toUser.username)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
                StatusBadge(status: trade.status)
            }
            Divider()
                .background(Theme.divider)
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("You're trading")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                    ForEach(trade.itemsFromMe.prefix(2)) { item in
                        Text("• \(item.title)")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.textPrimary)
                            .lineLimit(1)
                    }
                    if trade.itemsFromMe.count > 2 {
                        Text("+ \(trade.itemsFromMe.count - 2) more")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    Text("You're receiving")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                    ForEach(trade.itemsFromThem.prefix(2)) { item in
                        Text("\(item.title) •")
                            .font(.system(size: 13))
                            .foregroundColor(Theme.textPrimary)
                            .lineLimit(1)
                    }
                    if trade.itemsFromThem.count > 2 {
                        Text("+ \(trade.itemsFromThem.count - 2) more")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
            Button(action: { showingDetails = true }) {
                Text("View Details")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.inputBackground)
                    .cornerRadius(8)
            }
        }
        .padding(20)
        .background(Theme.card)
        .cornerRadius(12)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .sheet(isPresented: $showingDetails) {
            TradeDetailView(trade: trade)
        }
    }
}

struct StatusBadge: View {
    let status: TradeStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(status.isActive ? Theme.accent : Theme.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(status.isActive ? Theme.accentMuted : Theme.inputBackground)
            .cornerRadius(6)
    }
}

struct EmptyTradesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 48))
                .foregroundColor(Theme.placeholder)
            Text("No Active Trades")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            Text("Start browsing and propose a trade!")
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
    }
}

#Preview {
    TradesView()
        .environmentObject(AppState())
}

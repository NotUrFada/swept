//
//  FeedItemView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct FeedItemView: View {
    let item: FeedItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // User strip
            HStack {
                HStack(spacing: 8) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(avatarBackgroundColor)
                            .frame(width: 32, height: 32)
                        
                        Text(item.avatarInitials)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(avatarForegroundColor)
                    }
                    
                    Text(item.username)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "111111"))
                    
                    if item.isVerified {
                        Circle()
                            .fill(Color(hex: "2ECC71"))
                            .frame(width: 6, height: 6)
                    }
                }
                
                Spacer()
                
                Text("Closet: \(item.closetValue)")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "9CA3AF"))
            }
            
            // Item image placeholder
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "F3F4F6"))
                .aspectRatio(4/5, contentMode: .fit)
                .overlay(
                    Image(systemName: "photo")
                        .font(.system(size: 48))
                        .foregroundColor(Color(hex: "CCCCCC"))
                )
            
            // Item details
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.itemTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "111111"))
                    
                    Text(item.itemDetails)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "9CA3AF"))
                }
                
                Spacer()
                
                Button(action: {}) {
                    Text("Trade")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(hex: "111111"))
                        .cornerRadius(8)
                }
            }
        }
    }
    
    private var avatarBackgroundColor: Color {
        switch item.avatarColor {
        case "blue":
            return Color(hex: "E0F2FE")
        default:
            return Color(hex: "F3F4F6")
        }
    }
    
    private var avatarForegroundColor: Color {
        switch item.avatarColor {
        case "blue":
            return Color(hex: "0284C7")
        default:
            return Color(hex: "9CA3AF")
        }
    }
}

#Preview {
    FeedItemView(item: FeedItem.sampleData[0])
        .padding()
}

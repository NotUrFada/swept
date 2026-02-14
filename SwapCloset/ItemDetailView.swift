//
//  ItemDetailView.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import SwiftUI

struct ItemDetailView: View {
    let item: ClosetItem
    let user: UserProfile
    var imageData: Data? = nil
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    itemImage
                        .frame(height: 280)
                        .frame(maxWidth: .infinity)
                        .clipped()
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text(item.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Theme.textPrimary)
                        
                        Text(String(format: "$%.0f", item.estimatedValue))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Theme.textPrimary)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            if let brand = item.brand {
                                DetailRow(label: "Brand", value: brand)
                            }
                            if let size = item.size {
                                DetailRow(label: "Size", value: size)
                            }
                            DetailRow(label: "Condition", value: item.condition)
                            DetailRow(label: "Category", value: item.category)
                        }
                        
                        Divider()
                            .background(Theme.divider)
                        
                        if let description = item.description, !description.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Description")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Theme.textSecondary)
                                Text(description)
                                    .font(.system(size: 15))
                                    .foregroundColor(Theme.textPrimary)
                            }
                        }
                        
                        Divider()
                            .background(Theme.divider)
                        
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Theme.inputBackground)
                                    .frame(width: 40, height: 40)
                                Text(user.avatarInitials.isEmpty ? "?" : user.avatarInitials)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Theme.textTertiary)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.username)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Theme.textPrimary)
                                Text(user.formattedClosetValue + " closet")
                                    .font(.system(size: 13))
                                    .foregroundColor(Theme.textSecondary)
                            }
                            Spacer(minLength: 0)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .padding(.bottom, 40)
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
    
    @ViewBuilder
    private var itemImage: some View {
        ZStack {
            if let data = imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if let urlString = item.images.first, urlString.hasPrefix("http"), let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure, .empty:
                        itemImagePlaceholder
                    @unknown default:
                        itemImagePlaceholder
                    }
                }
            } else {
                itemImagePlaceholder
            }
        }
    }
    
    private var itemImagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 0)
            .fill(Theme.inputBackground)
            .overlay(
                Image(systemName: "photo")
                    .font(.system(size: 64))
                    .foregroundColor(Theme.placeholder)
            )
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Theme.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Theme.textPrimary)
        }
    }
}

#Preview {
    ItemDetailView(
        item: ClosetItem.sampleItems[0],
        user: UserProfile.sampleUsers[0]
    )
}

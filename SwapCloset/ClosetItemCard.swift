//
//  ClosetItemCard.swift
//  SwapCloset
//

import SwiftUI

struct ClosetItemCard: View {
    let item: ClosetItem
    var imageData: Data? = nil
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                imageView
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    
                    HStack(spacing: 4) {
                        if let size = item.size {
                            Text(size)
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textSecondary)
                        }
                        if item.size != nil {
                            Text("·")
                                .foregroundColor(Theme.textSecondary)
                        }
                        Text(item.condition)
                            .font(.system(size: 12))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(1)
                    }
                    
                    Text(String(format: "$%.0f", item.estimatedValue))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                        .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(Theme.card)
            .cornerRadius(12)
            .clipped()
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    @ViewBuilder
    private var imageView: some View {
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
                        imagePlaceholder
                    @unknown default:
                        imagePlaceholder
                    }
                }
            } else {
                imagePlaceholder
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .aspectRatio(4/5, contentMode: .fit)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .contentShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var imagePlaceholder: some View {
        ZStack {
            Theme.inputBackground
            Image(systemName: "photo")
                .font(.system(size: 32))
                .foregroundColor(Theme.placeholder)
        }
    }
}

#Preview {
    ClosetItemCard(item: ClosetItem.sampleItems[0]) {}
        .padding()
        .background(Theme.background)
}

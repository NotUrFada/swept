//
//  Models.swift
//  SwapCloset
//
//  Created on Feb 12, 2026.
//

import Foundation

// MARK: - Closet Item
struct ClosetItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let brand: String?
    let size: String?
    let condition: String
    let category: String
    let estimatedValue: Double
    let images: [String] // URLs or placeholder identifiers
    let description: String?
    let isAvailable: Bool
}

// MARK: - User Profile
struct UserProfile: Identifiable {
    let id = UUID()
    var backendUserId: String?
    let username: String
    let displayName: String
    let avatarInitials: String
    let avatarColor: String
    var avatarImageURL: String?
    let isVerified: Bool
    let closetItems: [ClosetItem]
    let location: String?
    
    var closetValue: Double {
        closetItems.reduce(0) { $0 + $1.estimatedValue }
    }
    
    var formattedClosetValue: String {
        let value = closetValue
        if value >= 1000 {
            return String(format: "$%.1fk", value / 1000)
        }
        return String(format: "$%.0f", value)
    }
}

// MARK: - Trade Proposal
struct TradeProposal: Identifiable {
    let id = UUID()
    let fromUser: UserProfile
    let toUser: UserProfile
    let itemsFromMe: [ClosetItem]
    let itemsFromThem: [ClosetItem]
    let status: TradeStatus
    let createdAt: Date
    let tradeNumber: String
    
    var totalValueFromMe: Double {
        itemsFromMe.reduce(0) { $0 + $1.estimatedValue }
    }
    
    var totalValueFromThem: Double {
        itemsFromThem.reduce(0) { $0 + $1.estimatedValue }
    }
}

// MARK: - Trade Status
enum TradeStatus: String, CaseIterable {
    case pending = "Pending"
    case sentForVerification = "Sent for Verification"
    case verificationUnderway = "Verification Underway"
    case verified = "Verified"
    case shippedToVerification = "Shipped to Verification"
    case verificationReceived = "Verification Received"
    case shippedToRecipient = "Shipped to Recipient"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var isActive: Bool {
        switch self {
        case .pending, .sentForVerification, .verificationUnderway, .verified,
             .shippedToVerification, .verificationReceived, .shippedToRecipient:
            return true
        case .completed, .cancelled:
            return false
        }
    }
    
    var isCompleted: Bool {
        self == .completed
    }
}

// MARK: - Sample Data
extension UserProfile {
    static let sampleUsers: [UserProfile] = [
        UserProfile(
            backendUserId: nil,
            username: "josh_m",
            displayName: "Josh M.",
            avatarInitials: "JM",
            avatarColor: "gray",
            avatarImageURL: nil,
            isVerified: true,
            closetItems: [
                ClosetItem(
                    title: "Arc'teryx Beta LT Jacket",
                    brand: "Arc'teryx",
                    size: "M",
                    condition: "Worn twice",
                    category: "Outerwear",
                    estimatedValue: 350.0,
                    images: ["arc1"],
                    description: "Excellent condition, barely worn",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Nike Dunk Low",
                    brand: "Nike",
                    size: "10",
                    condition: "New with box",
                    category: "Sneakers",
                    estimatedValue: 120.0,
                    images: ["nike1"],
                    description: "Deadstock",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Vintage Levi's 501",
                    brand: "Levi's",
                    size: "32x32",
                    condition: "Good",
                    category: "Denim",
                    estimatedValue: 85.0,
                    images: ["levis1"],
                    description: "Classic fit, some wear",
                    isAvailable: true
                )
            ],
            location: "San Francisco, CA"
        ),
        UserProfile(
            backendUserId: nil,
            username: "anna_studio",
            displayName: "Anna S.",
            avatarInitials: "AS",
            avatarColor: "blue",
            avatarImageURL: nil,
            isVerified: false,
            closetItems: [
                ClosetItem(
                    title: "Acne Studios Scarf",
                    brand: "Acne Studios",
                    size: "One Size",
                    condition: "New with tags",
                    category: "Accessories",
                    estimatedValue: 280.0,
                    images: ["acne1"],
                    description: "Never worn",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Stüssy Hoodie",
                    brand: "Stüssy",
                    size: "M",
                    condition: "Excellent",
                    category: "Tops",
                    estimatedValue: 95.0,
                    images: ["stussy1"],
                    description: "Minimal wear",
                    isAvailable: true
                )
            ],
            location: "New York, NY"
        ),
        UserProfile(
            backendUserId: nil,
            username: "jamie_clarke",
            displayName: "Jamie C.",
            avatarInitials: "JC",
            avatarColor: "purple",
            avatarImageURL: nil,
            isVerified: true,
            closetItems: [
                ClosetItem(
                    title: "Vintage 1990s Graphic Tee",
                    brand: "Vintage",
                    size: "L",
                    condition: "Mint",
                    category: "Tops",
                    estimatedValue: 65.0,
                    images: ["vintage1"],
                    description: "Heavyweight cotton, perfect condition",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Carhartt WIP Pants",
                    brand: "Carhartt WIP",
                    size: "32",
                    condition: "Good",
                    category: "Pants",
                    estimatedValue: 110.0,
                    images: ["carhartt1"],
                    description: "Some fading",
                    isAvailable: true
                )
            ],
            location: "Los Angeles, CA"
        ),
        UserProfile(
            backendUserId: nil,
            username: "morgan_style",
            displayName: "Morgan K.",
            avatarInitials: "MK",
            avatarColor: "green",
            avatarImageURL: nil,
            isVerified: true,
            closetItems: [
                ClosetItem(
                    title: "Patagonia Better Sweater",
                    brand: "Patagonia",
                    size: "S",
                    condition: "Like new",
                    category: "Tops",
                    estimatedValue: 89.0,
                    images: ["patagonia1"],
                    description: "Fleece, rarely worn",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Dr. Martens 1460",
                    brand: "Dr. Martens",
                    size: "8",
                    condition: "Broken in",
                    category: "Footwear",
                    estimatedValue: 140.0,
                    images: ["dm1"],
                    description: "Classic black",
                    isAvailable: true
                )
            ],
            location: "Austin, TX"
        ),
        UserProfile(
            backendUserId: nil,
            username: "taylor_vibes",
            displayName: "Taylor R.",
            avatarInitials: "TR",
            avatarColor: "teal",
            avatarImageURL: nil,
            isVerified: false,
            closetItems: [
                ClosetItem(
                    title: "Lululemon Align Leggings",
                    brand: "Lululemon",
                    size: "4",
                    condition: "Excellent",
                    category: "Bottoms",
                    estimatedValue: 78.0,
                    images: ["lulu1"],
                    description: "Black, 25\"",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Reformation Dress",
                    brand: "Reformation",
                    size: "XS",
                    condition: "New with tags",
                    category: "Dresses",
                    estimatedValue: 198.0,
                    images: ["ref1"],
                    description: "Floral midi",
                    isAvailable: true
                )
            ],
            location: "Seattle, WA"
        ),
        UserProfile(
            backendUserId: nil,
            username: "devon_co",
            displayName: "Devon P.",
            avatarInitials: "DP",
            avatarColor: "orange",
            avatarImageURL: nil,
            isVerified: true,
            closetItems: [
                ClosetItem(
                    title: "The North Face Nuptse",
                    brand: "The North Face",
                    size: "L",
                    condition: "Worn once",
                    category: "Outerwear",
                    estimatedValue: 220.0,
                    images: ["tnf1"],
                    description: "Black, puffer",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "New Balance 550",
                    brand: "New Balance",
                    size: "11",
                    condition: "Deadstock",
                    category: "Sneakers",
                    estimatedValue: 130.0,
                    images: ["nb1"],
                    description: "White/green",
                    isAvailable: true
                )
            ],
            location: "Chicago, IL"
        ),
        UserProfile(
            backendUserId: nil,
            username: "sam_curated",
            displayName: "Sam L.",
            avatarInitials: "SL",
            avatarColor: "gray",
            avatarImageURL: nil,
            isVerified: false,
            closetItems: [
                ClosetItem(
                    title: "Uniqlo U Oversized Tee",
                    brand: "Uniqlo",
                    size: "M",
                    condition: "Good",
                    category: "Tops",
                    estimatedValue: 25.0,
                    images: ["uniqlo1"],
                    description: "Gray, minimal wear",
                    isAvailable: true
                ),
                ClosetItem(
                    title: "Everlane Day Glove",
                    brand: "Everlane",
                    size: "8",
                    condition: "Like new",
                    category: "Footwear",
                    estimatedValue: 95.0,
                    images: ["everlane1"],
                    description: "Tan leather",
                    isAvailable: true
                )
            ],
            location: "Portland, OR"
        )
    ]
}

extension ClosetItem {
    static let sampleItems: [ClosetItem] = [
        ClosetItem(
            title: "Arc'teryx Beta LT",
            brand: "Arc'teryx",
            size: "M",
            condition: "Worn twice",
            category: "Outerwear",
            estimatedValue: 350.0,
            images: ["arc1"],
            description: "Excellent condition",
            isAvailable: true
        ),
        ClosetItem(
            title: "Acne Studios Scarf",
            brand: "Acne Studios",
            size: "One Size",
            condition: "New with tags",
            category: "Accessories",
            estimatedValue: 280.0,
            images: ["acne1"],
            description: "Never worn",
            isAvailable: true
        ),
        ClosetItem(
            title: "Vintage 1990s Graphic Tee",
            brand: "Vintage",
            size: "L",
            condition: "Mint",
            category: "Tops",
            estimatedValue: 65.0,
            images: ["vintage1"],
            description: "Heavyweight cotton",
            isAvailable: true
        )
    ]
}

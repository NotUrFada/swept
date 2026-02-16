//
//  BackendService.swift
//  SwapCloset
//
//  Uses Supabase (Postgres + Storage). Run the SQL in SUPABASE_SETUP.md to create tables.
//

import Foundation
import SwiftUI
import Supabase

// MARK: - DTOs (snake_case for Supabase PostgREST)

struct UserProfileDTO: Codable {
    var userId: String
    var username: String
    var displayName: String
    var email: String?
    var avatarColor: String
    var avatarURL: String?
    var location: String?
    var hasCompletedOnboarding: Bool?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case username
        case displayName = "display_name"
        case email
        case avatarColor = "avatar_color"
        case avatarURL = "avatar_url"
        case location
        case hasCompletedOnboarding = "has_completed_onboarding"
        case createdAt = "created_at"
    }
}

struct ClosetItemDTO: Codable {
    var userId: String
    var itemId: String
    var title: String
    var brand: String?
    var size: String?
    var condition: String
    var category: String
    var estimatedValue: Double
    var imageURL: String?
    var description: String?
    var isAvailable: Bool
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case itemId = "item_id"
        case title
        case brand
        case size
        case condition
        case category
        case estimatedValue = "estimated_value"
        case imageURL = "image_url"
        case description
        case isAvailable = "is_available"
        case createdAt = "created_at"
    }
}

struct TradeDTO: Codable {
    var tradeId: String
    var tradeNumber: String
    var fromUserId: String
    var toUserId: String
    var itemIdsFromMe: [String]
    var itemIdsFromThem: [String]
    var status: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case tradeId = "trade_id"
        case tradeNumber = "trade_number"
        case fromUserId = "from_user_id"
        case toUserId = "to_user_id"
        case itemIdsFromMe = "item_ids_from_me"
        case itemIdsFromThem = "item_ids_from_them"
        case status
        case createdAt = "created_at"
    }
}

// MARK: - BackendService

final class BackendService: ObservableObject {
    static let shared = BackendService()
    private let client = SupabaseConfig.client

    private init() {}

    func createUserIfNeeded(userId: String, email: String?, username: String, displayName: String) async throws {
        if let _ = try await fetchUserProfile(userId: userId) { return }
        let row = UserProfileDTO(
            userId: userId,
            username: username,
            displayName: displayName,
            email: email,
            avatarColor: "gray",
            avatarURL: nil,
            location: nil,
            hasCompletedOnboarding: false,
            createdAt: Date()
        )
        try await client.from("profiles").insert(row).execute()
    }

    func fetchUserProfile(userId: String) async throws -> UserProfileDTO? {
        let rows: [UserProfileDTO] = try await client.from("profiles")
            .select()
            .eq("user_id", value: userId)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    func updateUserProfile(userId: String, username: String?, displayName: String?, avatarURL: String?, location: String?) async throws {
        struct ProfileUpdate: Encodable {
            let username: String?
            let display_name: String?
            let avatar_url: String?
            let location: String?
            enum CodingKeys: String, CodingKey { case username, display_name, avatar_url, location }
            func encode(to encoder: Encoder) throws {
                var c = encoder.container(keyedBy: CodingKeys.self)
                if let u = username { try c.encode(u, forKey: .username) }
                if let d = display_name { try c.encode(d, forKey: .display_name) }
                if let a = avatar_url { try c.encode(a, forKey: .avatar_url) }
                if let l = location { try c.encode(l, forKey: .location) }
            }
        }
        let payload = ProfileUpdate(username: username, display_name: displayName, avatar_url: avatarURL, location: location)
        try await client.from("profiles").update(payload).eq("user_id", value: userId).execute()
    }

    func uploadProfileImage(userId: String, imageData: Data) async throws -> String {
        let filename = "\(userId)_\(Int(Date().timeIntervalSince1970)).jpg"
        let path = "profiles/\(filename)"
        _ = try await client.storage.from("profiles").upload(path, data: imageData, options: FileOptions(contentType: "image/jpeg"))
        let url = try client.storage.from("profiles").getPublicURL(path: path)
        return url.absoluteString
    }

    func setOnboardingCompleted(userId: String) async throws {
        struct OnboardingUpdate: Encodable {
            let has_completed_onboarding: Bool
        }
        try await client.from("profiles").update(OnboardingUpdate(has_completed_onboarding: true)).eq("user_id", value: userId).execute()
    }

    func uploadClosetImage(userId: String, itemId: String, imageData: Data) async throws -> String {
        let path = "\(userId)/\(itemId).jpg"
        _ = try await client.storage.from("closet").upload(path, data: imageData, options: FileOptions(contentType: "image/jpeg"))
        let url = try client.storage.from("closet").getPublicURL(path: path)
        return url.absoluteString
    }

    func addClosetItem(userId: String, item: ClosetItem, imageData: Data?, imageURL: String?) async throws {
        let itemId = item.id.uuidString
        var url = imageURL
        if let data = imageData {
            url = try await uploadClosetImage(userId: userId, itemId: itemId, imageData: data)
        }
        let row = ClosetItemDTO(
            userId: userId,
            itemId: itemId,
            title: item.title,
            brand: item.brand,
            size: item.size,
            condition: item.condition,
            category: item.category,
            estimatedValue: item.estimatedValue,
            imageURL: url,
            description: item.description,
            isAvailable: item.isAvailable,
            createdAt: Date()
        )
        try await client.from("closet_items").insert(row).execute()
    }

    func fetchClosetItems(userId: String) async throws -> [ClosetItemDTO] {
        let rows: [ClosetItemDTO] = try await client.from("closet_items")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: false)
            .execute()
            .value
        return rows
    }

    func createTrade(fromUserId: String, toUserId: String, itemsFromMe: [ClosetItem], itemsFromThem: [ClosetItem]) async throws -> String {
        let tradeId = UUID().uuidString
        let tradeNumber = String(Int.random(in: 1000...9999))
        let row = TradeDTO(
            tradeId: tradeId,
            tradeNumber: tradeNumber,
            fromUserId: fromUserId,
            toUserId: toUserId,
            itemIdsFromMe: itemsFromMe.map { $0.id.uuidString },
            itemIdsFromThem: itemsFromThem.map { $0.id.uuidString },
            status: TradeStatus.pending.rawValue,
            createdAt: Date()
        )
        try await client.from("trades").insert(row).execute()
        return tradeNumber
    }

    func fetchTrades(userId: String) async throws -> [TradeDTO] {
        let from: [TradeDTO] = try await client.from("trades").select().eq("from_user_id", value: userId).execute().value
        let to: [TradeDTO] = try await client.from("trades").select().eq("to_user_id", value: userId).execute().value
        let byId: [String: TradeDTO] = Dictionary(uniqueKeysWithValues: (from + to).map { ($0.tradeId, $0) })
        return byId.values.sorted { $0.createdAt > $1.createdAt }
    }

    func fetchDiscoverUsers(limit: Int) async throws -> [UserProfileDTO] {
        let rows: [UserProfileDTO] = try await client.from("profiles").select().limit(limit).execute().value
        return rows
    }
}

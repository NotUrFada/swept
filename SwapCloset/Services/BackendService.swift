//
//  BackendService.swift
//  SwapCloset
//
//  Add FirebaseFirestore and FirebaseStorage to your target.
//

import Foundation
import SwiftUI

#if canImport(FirebaseFirestore)
import FirebaseFirestore
import FirebaseStorage
#endif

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
}

struct ClosetItemDTO: Codable {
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
}

final class BackendService: ObservableObject {
    static let shared = BackendService()
    
    #if canImport(FirebaseFirestore)
    private let db = Firestore.firestore()
    private let storage = Storage.storage()
    #endif
    
    private init() {}
    
    func createUserIfNeeded(userId: String, email: String?, username: String, displayName: String) async throws {
        #if canImport(FirebaseFirestore)
        let ref = db.collection("users").document(userId)
        let existing = try await ref.getDocument()
        guard !existing.exists else { return }
        let dto = UserProfileDTO(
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
        try ref.setData(from: dto)
        #endif
    }
    
    func fetchUserProfile(userId: String) async throws -> UserProfileDTO? {
        #if canImport(FirebaseFirestore)
        let doc = try await db.collection("users").document(userId).getDocument()
        return try doc.data(as: UserProfileDTO.self)
        #else
        return nil
        #endif
    }
    
    func updateUserProfile(userId: String, username: String?, displayName: String?, avatarURL: String?, location: String?) async throws {
        #if canImport(FirebaseFirestore)
        var data: [String: Any] = [:]
        if let u = username { data["username"] = u }
        if let d = displayName { data["displayName"] = d }
        if let a = avatarURL { data["avatarURL"] = a }
        if let l = location { data["location"] = l }
        guard !data.isEmpty else { return }
        try await db.collection("users").document(userId).updateData(data)
        #endif
    }
    
    func uploadProfileImage(userId: String, imageData: Data) async throws -> String {
        #if canImport(FirebaseFirestore)
        // Unique path per upload so the new URL isn't cached and the new photo shows immediately
        let filename = "\(userId)_\(Int(Date().timeIntervalSince1970)).jpg"
        let ref = storage.reference().child("profiles/\(filename)")
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        _ = try await ref.putDataAsync(imageData, metadata: metadata)
        return try await ref.downloadURL().absoluteString
        #else
        return ""
        #endif
    }
    
    func setOnboardingCompleted(userId: String) async throws {
        #if canImport(FirebaseFirestore)
        try await db.collection("users").document(userId).updateData(["hasCompletedOnboarding": true])
        #endif
    }
    
    func uploadClosetImage(userId: String, itemId: String, imageData: Data) async throws -> String {
        #if canImport(FirebaseFirestore)
        let ref = storage.reference().child("closet/\(userId)/\(itemId).jpg")
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        _ = try await ref.putDataAsync(imageData, metadata: metadata)
        return try await ref.downloadURL().absoluteString
        #else
        return ""
        #endif
    }
    
    func addClosetItem(userId: String, item: ClosetItem, imageData: Data?, imageURL: String?) async throws {
        #if canImport(FirebaseFirestore)
        let itemId = item.id.uuidString
        var url = imageURL
        if let data = imageData {
            url = try await uploadClosetImage(userId: userId, itemId: itemId, imageData: data)
        }
        let dto = ClosetItemDTO(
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
        try db.collection("users").document(userId).collection("closet").document(itemId).setData(from: dto)
        #endif
    }
    
    func fetchClosetItems(userId: String) async throws -> [ClosetItemDTO] {
        #if canImport(FirebaseFirestore)
        let snap = try await db.collection("users").document(userId).collection("closet").order(by: "createdAt", descending: true).getDocuments()
        return snap.documents.compactMap { try? $0.data(as: ClosetItemDTO.self) }
        #else
        return []
        #endif
    }
    
    func createTrade(fromUserId: String, toUserId: String, itemsFromMe: [ClosetItem], itemsFromThem: [ClosetItem]) async throws -> String {
        #if canImport(FirebaseFirestore)
        let tradeId = UUID().uuidString
        let tradeNumber = String(Int.random(in: 1000...9999))
        let dto = TradeDTO(
            tradeId: tradeId,
            tradeNumber: tradeNumber,
            fromUserId: fromUserId,
            toUserId: toUserId,
            itemIdsFromMe: itemsFromMe.map { $0.id.uuidString },
            itemIdsFromThem: itemsFromThem.map { $0.id.uuidString },
            status: TradeStatus.pending.rawValue,
            createdAt: Date()
        )
        try db.collection("trades").document(tradeId).setData(from: dto)
        return tradeNumber
        #else
        return String(Int.random(in: 1000...9999))
        #endif
    }
    
    func fetchTrades(userId: String) async throws -> [TradeDTO] {
        #if canImport(FirebaseFirestore)
        let snap = try await db.collection("trades").whereField("fromUserId", isEqualTo: userId).getDocuments()
        let snap2 = try await db.collection("trades").whereField("toUserId", isEqualTo: userId).getDocuments()
        let set = Set(snap.documents.map(\.documentID) + snap2.documents.map(\.documentID))
        var all: [TradeDTO] = []
        for id in set {
            if let doc = try? await db.collection("trades").document(id).getDocument(),
               let dto = try? doc.data(as: TradeDTO.self) { all.append(dto) }
        }
        return all.sorted { $0.createdAt > $1.createdAt }
        #else
        return []
        #endif
    }
    
    func fetchDiscoverUsers(limit: Int) async throws -> [UserProfileDTO] {
        #if canImport(FirebaseFirestore)
        let snap = try await db.collection("users").limit(to: limit).getDocuments()
        return snap.documents.compactMap { try? $0.data(as: UserProfileDTO.self) }
        #else
        return []
        #endif
    }
}

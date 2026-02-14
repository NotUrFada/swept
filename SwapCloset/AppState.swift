//
//  AppState.swift
//  SwapCloset
//

import Foundation
import SwiftUI

class AppState: ObservableObject {
    @Published var currentUser: UserProfile
    @Published var activeTrades: [TradeProposal] = []
    @Published var userAddedClosetItems: [ClosetItem] = []
    @Published var closetItemImages: [UUID: Data] = [:]
    @Published var closetItemRemoteURLs: [UUID: String] = [:]
    @Published var isSyncing: Bool = false
    /// When true, user has completed onboarding (from backend). Used so returning users skip onboarding.
    @Published var hasCompletedOnboardingFromBackend: Bool = false
    /// Single source of truth for "show main app": true = skip onboarding (persisted per user so it only runs once).
    @Published var hasCompletedOnboarding: Bool = false
    
    private var currentUserId: String?
    
    private static func onboardingKey(for userId: String) -> String { "onboarding_done_\(userId)" }
    
    /// Use when you need to filter out the current user (e.g. discover feed).
    var signedInUserId: String? { currentUserId }
    
    private static var placeholderUser: UserProfile {
        UserProfile(
            backendUserId: nil,
            username: "",
            displayName: "",
            avatarInitials: "",
            avatarColor: "gray",
            avatarImageURL: nil,
            isVerified: false,
            closetItems: [],
            location: nil
        )
    }
    
    init() {
        self.currentUser = Self.placeholderUser
    }
    
    var myClosetItems: [ClosetItem] {
        currentUser.closetItems + userAddedClosetItems
    }
    
    func setCurrentUserId(_ id: String) {
        currentUserId = id
        // Restore persisted onboarding state so returning users never see onboarding again
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: Self.onboardingKey(for: id))
    }
    
    func clearForSignOut() {
        currentUserId = nil
        currentUser = Self.placeholderUser
        userAddedClosetItems = []
        closetItemImages = [:]
        closetItemRemoteURLs = [:]
        activeTrades = []
        hasCompletedOnboardingFromBackend = false
        hasCompletedOnboarding = false
    }
    
    func setOnboardingCompleted() {
        hasCompletedOnboardingFromBackend = true
        hasCompletedOnboarding = true
        if let uid = currentUserId {
            UserDefaults.standard.set(true, forKey: Self.onboardingKey(for: uid))
        }
    }
    
    func updateCurrentUser(displayName: String? = nil, username: String? = nil, location: String? = nil, avatarImageURL: String? = nil) {
        let u = currentUser
        currentUser = UserProfile(
            backendUserId: u.backendUserId,
            username: username ?? u.username,
            displayName: displayName ?? u.displayName,
            avatarInitials: (displayName ?? u.displayName).isEmpty ? String((username ?? u.username).prefix(2)).uppercased() : String((displayName ?? u.displayName).prefix(2)).uppercased(),
            avatarColor: u.avatarColor,
            avatarImageURL: avatarImageURL ?? u.avatarImageURL,
            isVerified: u.isVerified,
            closetItems: u.closetItems,
            location: location ?? u.location
        )
    }
    
    func loadFromBackend() async {
        guard let uid = currentUserId else { return }
        isSyncing = true
        defer { isSyncing = false }
        
        do {
                if let dto = try await BackendService.shared.fetchUserProfile(userId: uid) {
                await MainActor.run {
                    currentUser = UserProfile(
                        backendUserId: uid,
                        username: dto.username,
                        displayName: dto.displayName,
                        avatarInitials: String(dto.displayName.prefix(2)).uppercased(),
                        avatarColor: dto.avatarColor,
                        avatarImageURL: dto.avatarURL,
                        isVerified: false,
                        closetItems: [],
                        location: dto.location
                    )
                    let completed = dto.hasCompletedOnboarding ?? false
                    hasCompletedOnboardingFromBackend = completed
                    hasCompletedOnboarding = completed
                    UserDefaults.standard.set(completed, forKey: Self.onboardingKey(for: uid))
                }
            }
            let items = try await BackendService.shared.fetchClosetItems(userId: uid)
            let converted: [ClosetItem] = items.map { dto in
                ClosetItem(
                    title: dto.title,
                    brand: dto.brand,
                    size: dto.size,
                    condition: dto.condition,
                    category: dto.category,
                    estimatedValue: dto.estimatedValue,
                    images: dto.imageURL.map { [$0] } ?? [],
                    description: dto.description,
                    isAvailable: dto.isAvailable
                )
            }
            await MainActor.run {
                userAddedClosetItems = converted
            }
            let trades = try await BackendService.shared.fetchTrades(userId: uid)
            await MainActor.run {
                // Real trades: could map TradeDTO → TradeProposal with user lookup later
                activeTrades = []
            }
        } catch {
            // Keep local state on error
        }
    }
    
    func addTrade(_ trade: TradeProposal) {
        activeTrades.append(trade)
    }
    
    func addClosetItem(_ item: ClosetItem, imageData: Data?) {
        userAddedClosetItems.append(item)
        if let data = imageData {
            closetItemImages[item.id] = data
        }
    }
    
    func addClosetItemAndSync(_ item: ClosetItem, imageData: Data?) async {
        addClosetItem(item, imageData: imageData)
        guard let uid = currentUserId else { return }
        do {
            try await BackendService.shared.addClosetItem(userId: uid, item: item, imageData: imageData, imageURL: nil)
            await loadFromBackend()
        } catch {
            // Keep local; could show retry
        }
    }
    
    func imageData(for itemId: UUID) -> Data? {
        closetItemImages[itemId]
    }
    
    func imageURL(for itemId: UUID) -> String? {
        closetItemRemoteURLs[itemId]
    }
}

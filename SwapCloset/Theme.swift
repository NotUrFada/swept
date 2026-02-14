//
//  Theme.swift
//  SwapCloset
//
//  Dark, easy-on-the-eyes color palette.
//

import SwiftUI

enum Theme {
    // Backgrounds — uniform grey (no black)
    static let background = Color(hex: "252525")
    static let backgroundSecondary = Color(hex: "252525")
    static let card = Color(hex: "2E2E2E")
    static let cardElevated = Color(hex: "363636")
    
    // Text
    static let textPrimary = Color(hex: "F5F5F5")
    static let textSecondary = Color(hex: "A3A3A3")
    static let textTertiary = Color(hex: "737373")
    
    // Accents (muted, easy on eyes)
    static let accent = Color(hex: "4ADE80")      // soft green
    static let accentSecondary = Color(hex: "34D399")
    static let accentMuted = Color(hex: "22C55E").opacity(0.3)
    
    // Borders & dividers
    static let border = Color(hex: "2D2D2D")
    static let divider = Color(hex: "333333")
    
    // Inputs
    static let inputBackground = Color(hex: "262626")
    static let placeholder = Color(hex: "525252")
    
    // Status
    static let success = Color(hex: "4ADE80")
    static let warning = Color(hex: "FBBF24")
    static let destructive = Color(hex: "F87171")
    
    // Overlays
    static let overlay = Color.black.opacity(0.5)
}

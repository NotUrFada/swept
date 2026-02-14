# SwapCloset iOS App

A native iOS trading app built with SwiftUI where users can trade clothing items from their virtual closets. No money involved - just shipping items through a middleman verification system.

## Features

✅ **FYP-Style Feed** - Vertical scrolling feed like TikTok/Instagram Reels  
✅ **Virtual Closets** - Each user has a virtual closet with items  
✅ **Trade Proposals** - Select items from both closets to propose trades  
✅ **Middleman Verification** - All trades go through verification hub  
✅ **Trade Tracking** - Timeline view showing trade progress  
✅ **Closet Value** - Automatic calculation and display of closet value  
✅ **Clean & Minimal Design** - Modern iOS design with clean interface  

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Setup Instructions

1. **Open Xcode** and create a new project:
   - Choose "iOS" → "App"
   - Product Name: `SwapCloset`
   - Interface: **SwiftUI**
   - Language: **Swift**

2. **Add all Swift files** to your project:
   - `SwapClosetApp.swift` - App entry point
   - `ContentView.swift` - Main tab navigation
   - `AppState.swift` - Global state management
   - `Models.swift` - Data models
   - `FYPFeedView.swift` - Main scrolling feed
   - `ProfileView.swift` - User closet view
   - `MyClosetView.swift` - Your closet
   - `TradeProposalView.swift` - Create trades
   - `TradeConfirmationView.swift` - Confirm trades
   - `TradesView.swift` - Active trades list
   - `TradeDetailView.swift` - Trade details
   - `ItemDetailView.swift` - Item details
   - `ClosetItemCard.swift` - Item card component
   - `Color+Hex.swift` - Color utilities

3. **Build and Run**:
   - Select an iPhone simulator (e.g., iPhone 15 Pro)
   - Press ⌘R to build and run

## App Structure

### Main Tabs
- **Feed** - FYP-style vertical scrolling feed
- **Browse** - Search and browse (placeholder)
- **Trades** - View all active trades
- **Closet** - Your personal closet

### Key Flows

1. **Browse Feed** → Swipe up/down to see items
2. **View Profile** → Tap avatar or "View Closet" button
3. **Propose Trade** → Tap "Propose Trade" on profile
4. **Select Items** → Choose items from both closets
5. **Confirm Trade** → Review and submit trade
6. **Track Trade** → View trade status in Trades tab

## State Management

The app uses `AppState` as a shared state object:
- `currentUser` - Currently logged in user
- `activeTrades` - List of all active trades

All trades are automatically saved when created and appear in the Trades tab.

## Sample Data

The app includes sample users and items:
- `josh_m` - Verified user with 3 items ($555 total)
- `anna_studio` - User with 2 items ($375 total)
- `jamie_clarke` - Verified user with 2 items ($175 total)

## Design

- **Colors**: Black (#111111), Gray (#9CA3AF), Green (#2ECC71)
- **Typography**: SF Pro system font
- **Layout**: Clean, minimal, iOS-native
- **Interactions**: Smooth animations and transitions

## Notes

- All trades go through middleman verification
- Closet values are calculated automatically
- Trade statuses update through timeline
- Sample data is included for testing

## Next Steps

To make this production-ready, you would need to:
- Add backend API integration
- Implement user authentication
- Add image upload functionality
- Connect to shipping APIs
- Add push notifications
- Implement real-time trade updates

# Setup Instructions for SwapCloset iOS App

## Option 1: Create Xcode Project Manually (Recommended)

1. **Open Xcode** and select "Create a new Xcode project"

2. **Choose template**: 
   - Select "iOS" → "App"
   - Click "Next"

3. **Configure project**:
   - Product Name: `SwapCloset`
   - Team: Select your development team
   - Organization Identifier: `com.yourname` (or your preferred identifier)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Click "Next"

4. **Save location**: 
   - Navigate to `/Users/cream/Downloads/swapt/`
   - **Important**: Uncheck "Create Git repository" if you don't want one
   - Click "Create"

5. **Replace default files**:
   - Delete the default `ContentView.swift` and `SwapClosetApp.swift` files Xcode created
   - Drag all the `.swift` files from the `swapt` folder into your Xcode project
   - Make sure "Copy items if needed" is checked
   - Add to target: SwapCloset

6. **Update Info.plist**:
   - Replace the default `Info.plist` with the provided one, or merge the settings

7. **Build and Run**:
   - Select an iPhone simulator (e.g., iPhone 15 Pro)
   - Press ⌘R to build and run

## Option 2: Using Xcode Command Line

If you have Xcode command line tools installed, you can create the project structure:

```bash
cd /Users/cream/Downloads/swapt
# Then follow Option 1 steps in Xcode GUI
```

## Project Structure

Your project should have these files:
- `SwapClosetApp.swift` - App entry point
- `ContentView.swift` - Main tab navigation
- `DiscoveryView.swift` - Discovery feed
- `TradeTrackerView.swift` - Trade timeline component
- `FeedItemView.swift` - Feed item component
- `Models.swift` - Data models
- `Color+Hex.swift` - Color utilities
- `Info.plist` - App configuration

## Notes

- The app requires iOS 15.0+ (set in project settings)
- All views use SwiftUI
- Colors are defined using hex values via the Color extension
- The app is designed for iPhone portrait orientation

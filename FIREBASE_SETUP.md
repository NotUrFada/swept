# Firebase Setup Guide — What You Need Right Now

Follow these steps to get Firebase working for SwapCloset.

---

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Name it: `SwapCloset` (or your preferred name)
4. **Disable** Google Analytics (optional, you can enable later)
5. Click **"Create project"**

---

## Step 2: Add iOS App to Firebase

1. In your Firebase project, click **"Add app"** → select **iOS** (Apple icon)
2. **iOS bundle ID:** Enter your app's Bundle ID
   - Find it in Xcode: Project → SwapCloset target → General → **Bundle Identifier**
   - Example: `com.yourname.SwapCloset` or `com.yourcompany.SwapCloset`
3. **App nickname:** `SwapCloset` (optional)
4. **App Store ID:** Leave blank for now
5. Click **"Register app"**

---

## Step 3: Download GoogleService-Info.plist

1. Firebase will show you a **"Download GoogleService-Info.plist"** button
2. **Download** the file
3. **Important:** Keep this file safe — you'll add it to Xcode next

---

## Step 4: Enable Authentication

1. In Firebase Console sidebar, go to **"Authentication"**
2. Click **"Get started"** (if first time)
3. Go to **"Sign-in method"** tab
4. Enable these providers:
   - **Email/Password:** Click → Enable → **Save**
   - **Apple** (Sign in with Apple): Click → Enable → **Save** (required for App Store if you offer other sign-in options)

---

## Step 5: Create Firestore Database

1. In sidebar, go to **"Firestore Database"**
2. Click **"Create database"**
3. Choose **"Start in test mode"** (for now — you'll add security rules before launch)
4. Select a **location** (choose closest to your users, e.g. `us-central1`)
5. Click **"Enable"**

### Firestore Security Rules (add these after setup)

Go to **Firestore Database → Rules** and paste:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users: anyone can read, only owner can write
    match /users/{userId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
      
      // Closet items: anyone can read, only owner can write
      match /closet/{itemId} {
        allow read: if true;
        allow write: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // Trades: users can read/write their own trades
    match /trades/{tradeId} {
      allow read: if request.auth != null && 
        (resource.data.fromUserId == request.auth.uid || 
         resource.data.toUserId == request.auth.uid);
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (resource.data.fromUserId == request.auth.uid || 
         resource.data.toUserId == request.auth.uid);
    }
  }
}
```

Click **"Publish"** when ready.

---

## Step 6: Enable Storage

1. In sidebar, go to **"Storage"**
2. Click **"Get started"**
3. Choose **"Start in test mode"** (for now)
4. Use the same **location** as Firestore
5. Click **"Done"**

### Storage Security Rules (required for profile + closet photos)

Go to **Storage → Rules** and paste (then click **Publish**):

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Profile photos: e.g. profiles/USERID_123.jpg — only that user can write
    match /profiles/{fileName} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    // Closet item images: only owner can write
    match /closet/{userId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

**Important:** Without the `profiles/` rule, profile photo upload in Edit Profile will fail (e.g. permission denied). Publish these rules in Firebase Console → Storage → Rules.

---

## Step 7: Add Firebase SDK to Xcode

1. Open your project in **Xcode**
2. **File → Add Package Dependencies...**
3. Paste this URL: `https://github.com/firebase/firebase-ios-sdk`
4. Click **"Add Package"**
5. When it loads, select these products (checkboxes):
   - ✅ **FirebaseAuth**
   - ✅ **FirebaseFirestore**
   - ✅ **FirebaseStorage**
   - ✅ **FirebaseCore**
6. Make sure **"Add to target: SwapCloset"** is selected
7. Click **"Add Package"**

---

## Step 8: Add GoogleService-Info.plist to Xcode

1. In Xcode, right-click the **SwapCloset** folder (blue icon)
2. Select **"Add Files to SwapCloset..."**
3. Navigate to where you downloaded **GoogleService-Info.plist**
4. **Important:** Check these boxes:
   - ✅ **"Copy items if needed"**
   - ✅ **"Add to targets: SwapCloset"**
5. Click **"Add"**
6. Verify the file appears in your project (should be at the root of SwapCloset folder)

---

## Step 9: Add Sign in with Apple Capability

1. In Xcode, select your project (top of file navigator)
2. Select the **SwapCloset** target
3. Go to **"Signing & Capabilities"** tab
4. Click **"+ Capability"**
5. Search for and add **"Sign in with Apple"**

---

## ✅ You're Done!

Once you've completed these steps:
- The app will use Firebase for authentication (login/signup)
- User profiles and closet items will sync to Firestore
- Images will upload to Firebase Storage
- Trades will be stored in Firestore

**Test it:** Run the app and try signing up with a new email/password. Check Firebase Console → Authentication → Users to see the new user appear.

---

## Quick Checklist

- [ ] Firebase project created
- [ ] iOS app added (with Bundle ID)
- [ ] GoogleService-Info.plist downloaded
- [ ] Authentication enabled (Email/Password + Apple)
- [ ] Firestore Database created
- [ ] Storage enabled
- [ ] Firebase SDK added to Xcode (4 products)
- [ ] GoogleService-Info.plist added to Xcode project
- [ ] Sign in with Apple capability added
- [ ] Security rules added (optional, but recommended before launch)

---

## Need Help?

- **Firebase Console:** https://console.firebase.google.com/
- **Firebase iOS Docs:** https://firebase.google.com/docs/ios/setup
- **Bundle ID not matching?** Make sure the Bundle ID in Xcode matches exactly what you entered in Firebase

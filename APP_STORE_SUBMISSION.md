# SwapCloset — App Store submission checklist

Use this checklist to get SwapCloset ready to upload and submit to the **App Store** (iOS).

---

## Done in the project (no action needed)

- **Sign in with Apple** — Capability added via `SwapCloset.entitlements`; Xcode will use it when you select your Team.
- **Privacy Policy & Terms links** — Settings opens **Privacy Policy** and **Terms of Service** from `AppConfig.swift`. You only need to host the pages and set the URLs (see below).
- **Hostable policy pages** — `docs/privacy-policy.html` and `docs/terms-of-service.html` are ready to host (e.g. your website or GitHub Pages).
- **Bundle ID** — Set to `com.swapcloset.app` (match this in Firebase and App Store Connect).
- **Version** — 1.0 (1). Camera and Photo Library usage strings are in Info.plist.
- **Firebase** — SDK and `GoogleService-Info.plist` are in the target; you still need to create the Firebase project and enable services (see below).

---

## Your one-time steps (do these before submit)

### 1. Firebase (required)

1. Go to [Firebase Console](https://console.firebase.google.com/) → create or open a project.
2. Add an **iOS app** with Bundle ID: **`com.swapcloset.app`**.
3. Download **GoogleService-Info.plist** and add it to the SwapCloset target in Xcode (replace the placeholder if needed).
4. **Authentication** → enable **Email/Password** and **Apple** (Sign in with Apple).
5. **Firestore Database** → create database; add security rules (see `FIREBASE_SETUP.md`).
6. **Storage** → enable; add rules for `profiles/` and `closet/` (see `FIREBASE_SETUP.md`).

Detailed steps and rule snippets: **FIREBASE_SETUP.md**.

---

### 2. Host Privacy Policy & Terms and set URLs

1. Host the two pages somewhere public, e.g.:
   - Your website: `https://yoursite.com/privacy` and `https://yoursite.com/terms`
   - Or upload `docs/privacy-policy.html` and `docs/terms-of-service.html` to GitHub Pages / Netlify / etc.
2. In Xcode, open **SwapCloset/AppConfig.swift** and set:
   - `privacyPolicyURL` → your live Privacy Policy URL
   - `termsOfServiceURL` → your live Terms of Service URL  
   (The app will open these from Settings.)
3. In **App Store Connect** → your app → **App Information**, set **Privacy Policy URL** to the same privacy URL.

---

### 3. Xcode signing

1. Open the project in Xcode.
2. Select the **SwapCloset** target → **Signing & Capabilities**.
3. Select your **Team** and ensure the Bundle ID is **com.swapcloset.app** (no signing errors).

---

### 4. App Store Connect

1. In [App Store Connect](https://appstoreconnect.apple.com/), create an app with Bundle ID **com.swapcloset.app** (if not already created).
2. Fill **App Information** (including the Privacy Policy URL from step 2).
3. Complete **App Privacy** (e.g. data collected: email, user-generated content, photos).
4. Add **screenshots** for required iPhone sizes (and iPad if you support it).
5. Set **Pricing** (e.g. free).

---

### 5. Archive and upload

1. In Xcode: **Product → Archive** (choose a real device or “Any iOS Device”).
2. In the Organizer: **Distribute App** → **App Store Connect** → upload.
3. In App Store Connect, select the new build, complete version metadata, and **Submit for Review**.

---

## Quick reference

| Item                       | Status / action                                      |
|----------------------------|------------------------------------------------------|
| Sign in with Apple         | Done (entitlement in project)                        |
| Privacy/Terms in app       | Done (Settings uses AppConfig URLs)                  |
| Hostable policy pages      | Done (`docs/privacy-policy.html`, `docs/terms-of-service.html`) |
| Set real policy URLs       | **You:** host pages, then set URLs in `AppConfig.swift` |
| Firebase project & plist   | **You:** create project, add iOS app, download plist |
| Firebase Auth (Email + Apple) | **You:** enable in Firebase Console               |
| Firestore & Storage + rules| **You:** create and add rules (see FIREBASE_SETUP.md) |
| App Store Connect (app, privacy, screenshots) | **You:** create app, add URL, privacy, screenshots |
| Archive & submit           | **You:** Product → Archive → Distribute → Submit      |

Once you complete the steps above, the app is ready to submit for review.

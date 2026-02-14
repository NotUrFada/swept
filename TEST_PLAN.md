# SwapCloset — Manual test plan

Use this checklist to verify all features. Run the app in the **Simulator** or on a **device** with Firebase configured (valid `GoogleService-Info.plist` and Auth/Firestore/Storage enabled).

---

## 1. Auth

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 1.1 | **Sign up** | Open app → Sign up → Enter email, password, username, display name, confirm password → Sign up | Account created; dismiss to main app or see onboarding |
| 1.2 | **Sign in** | Sign out if needed → Sign in with same email/password | Main app (tabs) or onboarding |
| 1.3 | **Forgot password** | Login → Forgot password? → Enter email → Send reset link | “Check your email” message; no crash |
| 1.4 | **Sign out** | Main app → Closet tab → gear → Sign Out | Back to Login screen |
| 1.5 | **Invalid login** | Sign in with wrong password or unknown email | Error message shown (no crash) |

---

## 2. Onboarding

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 2.1 | **New user sees onboarding** | Sign up with a new account | Onboarding screens appear |
| 2.2 | **Enter SwapCloset** | Complete onboarding → Tap “Enter SwapCloset” | Main app (tabs); no stuck loading |
| 2.3 | **Onboarding once** | Force quit app → Reopen (same account) | Main app directly; no onboarding again |

---

## 3. Feed (FYP)

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 3.1 | **Feed loads** | Open Feed tab | Either loading then list of users, or “No closets to show yet” if backend empty |
| 3.2 | **Swipe / cards** | If feed has users, swipe between cards | Cards change; no crash |
| 3.3 | **View profile** | Tap “View Closet” or avatar on a card | Profile sheet for that user |
| 3.4 | **Dummy data fallback** | With no backend users (or network error) | Message “No closets to show yet” or dummy users (per your build) |

---

## 4. My Closet

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 4.1 | **Header** | Open Closet tab | Your display name (or “Your Closet”); avatar or initials |
| 4.2 | **Closet list** | View closet items | Items from backend or empty state |
| 4.3 | **Add item** | Tap + → Fill title (required), optional photo/size/value/etc. → Save | New item appears in list; sheet dismisses |
| 4.4 | **Item photo** | Add item with photo → Save | Item card shows that photo (or placeholder if load slow) |
| 4.5 | **Item detail** | Tap an item | Detail sheet: image, title, price, condition, description, seller block |
| 4.6 | **Settings** | Tap gear | Settings sheet: Edit Profile, Closet Privacy, Permissions, Notifications, Terms, Privacy, Sign Out |

---

## 5. Edit profile & profile photo

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 5.1 | **Open Edit Profile** | Settings → Edit Profile | Form with current display name, username, location, avatar |
| 5.2 | **Change text** | Edit display name / username / location → Save | Success; My Closet header updates |
| 5.3 | **Profile photo** | Edit Profile → Tap avatar → Camera or Photo Library → Pick/capture → Save | Photo uploads; avatar updates in Edit Profile and on My Closet (if Firebase Storage rules allow) |
| 5.4 | **Cancel** | Edit Profile → Cancel | Dismiss without saving |
| 5.5 | **Validation** | Save with empty display name or username | Save disabled or error |

---

## 6. Browse & Trades

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 6.1 | **Browse tab** | Open Browse | Placeholder “Browse closets” (no crash) |
| 6.2 | **Trades tab** | Open Trades | Empty state or list of trades (trades load from backend; may be empty) |

---

## 7. Settings & links

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 7.1 | **Terms / Privacy** | Settings → Terms of Service or Privacy Policy | Opens in Safari (if URLs are valid in AppConfig) |
| 7.2 | **Sign out** | Settings → Sign Out | Back to Login |

---

## 8. Edge cases & stability

| # | Test | Steps | Expected |
|---|------|--------|----------|
| 8.1 | **No network** | Turn off Wi‑Fi/cellular → Use app (feed, closet, profile save) | Graceful failure or cached data; no crash |
| 8.2 | **Firebase not configured** | Run with invalid/missing GoogleService-Info or disabled Auth | App runs; auth may use dev fallback or show errors as designed |
| 8.3 | **Cold start** | Force quit → Reopen (logged-in account) | Main app; onboarding skipped if already completed |

---

## Code review notes (already verified)

- **Environment objects:** Login, Onboarding, ContentView, and tab content (Feed, Closet, Trades, Settings, Edit Profile, Add Item) receive `appState` and `auth` where needed.
- **Onboarding state:** Persisted per user in UserDefaults and synced to backend; returning users skip onboarding.
- **Closet images:** Items loaded from backend have `images: [url]`; cards and detail view show image from `item.images.first` when it’s an http URL, else local `imageData` or placeholder.
- **AppConfig:** Terms/Privacy URLs are optional; Settings only shows links when URLs are valid (no crash on invalid URL).
- **Reset password:** Error is assigned to `@State` in a MainActor.run block (no immutable capture issue).

---

## After testing

- If something fails, note: **screen**, **action**, **expected**, **actual** (or crash).
- Ensure **Firebase** (Auth, Firestore, Storage) and **Storage rules** (e.g. `profiles/`, `closet/`) are set per `FIREBASE_SETUP.md` so sign-in, profile photo, and closet photos work.

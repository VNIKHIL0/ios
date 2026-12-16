<p align="center">
  <img src="SubscriptionTracker/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="96" height="96" alt="SubTrack App Icon" />
</p>

<h1 align="center">SubTrack</h1>

<p align="center"><strong>Your recurring payments, organized.</strong></p>

SubTrack is a native iOS application built with SwiftUI and a modular MVVM architecture to help you track recurring subscriptions, monitor active monthly spend, and stay ahead of upcoming renewals—protected by Face ID.

---

## Screenshots

| Authentication | Overview Dashboard | Subscriptions List |
| :---: | :---: | :---: |
| <img src="screenshots/01-lock-screen.png" width="240" alt="Lock Screen" /> | <img src="screenshots/02-dashboard.png" width="240" alt="Dashboard" /> | <img src="screenshots/03-subscriptions.png" width="240" alt="Subscriptions List" /> |

---

## Highlights

- **Biometric Security** — Authenticates with **Face ID** (or Touch ID) on launch via `LocalAuthentication`, with automatic fallback to a validated local sign-in screen when biometrics are unavailable.
- **Overview Dashboard** — Displays active-only monthly recurring spend, projected annual cost, total and active plan counts, the subscription renewing next, and a category spend breakdown.
- **Live Search & Filtering** — Docked search bars on both the **Overview** and **Subscriptions** screens, paired with horizontal category filter chips and a status filter menu.
- **Full Lifecycle Management** — Add, inspect, edit, pause, cancel, or delete subscriptions (`Monthly`, `Quarterly`, and `Yearly` billing cycles) with instant updates to recurring spend.
- **Status-Aware Spend** — Only **Active** subscriptions count toward your combined monthly cost; **Paused** and **Cancelled** plans remain tracked without inflating your budget.
- **iPhone-First Design** — Portrait-locked iPhone experience (`TARGETED_DEVICE_FAMILY = 1`) featuring a custom `1024×1024` App Icon and lightweight category thumbnails in `Assets.xcassets`.

---

## Architecture

SubTrack follows a strict, feature-modular **MVVM** structure with Swift 6 strict concurrency:

```text
SubscriptionTracker/
├── App/
│   ├── SubscriptionTrackerApp.swift    # @main entry point
│   └── RootView.swift                  # Auth gate + TabView & NavigationStack routing
├── Models/
│   ├── Subscription.swift              # Core domain model & renewal date math
│   ├── BillingCycle.swift              # Monthly, Quarterly, Yearly normalization
│   ├── SubscriptionCategory.swift      # Categories, Asset thumbnails & tint colors
│   ├── SubscriptionStatus.swift        # Active, Paused, Cancelled spend rules
│   └── AuthModels.swift                # AuthState & BiometricCapability
├── Services/
│   ├── SubscriptionStore.swift         # @Observable JSON persistence & sample seeding
│   ├── BiometricAuthService.swift      # LAContext wrapper & local credential check
│   └── FormattingService.swift         # Currency, date & countdown formatting
├── Shared/
│   └── Components/
│       ├── ServiceThumbnailView.swift  # Lightweight Asset catalog thumbnails
│       └── StatusBadgeView.swift       # Semantic status pills
├── Features/
│   ├── Auth/                           # LockScreenView, LocalLoginCardView, AuthViewModel
│   ├── Dashboard/                      # DashboardView, DashboardViewModel & summary cards
│   ├── Subscriptions/                  # SubscriptionListView, search & category filters
│   ├── SubscriptionDetail/             # SubscriptionDetailView & status management
│   └── AddEditSubscription/            # AddEditSubscriptionView & form validation
└── Resources/
    ├── Assets.xcassets/                # AppIcon & 8 category thumbnail imagesets
    └── Info.plist                      # Portrait-only & NSFaceIDUsageDescription
```

---

## Requirements

- **Xcode 16+** (verified with Xcode 27.1 / Swift 6)
- **iOS 18.0+** (iPhone, Portrait orientation)

---

## Getting Started

1. **Open the project**
   ```bash
   open SubscriptionTracker.xcodeproj
   ```
2. **Select a Simulator**
   Choose the **SubscriptionTracker** scheme and an iPhone simulator (e.g., **iPhone 17** or **iPhone 18 Pro**).
3. **Build & Run**
   Press **Cmd + R**.

### Signing In on the Simulator
- **Face ID**: In the Simulator menu bar, select **Features → Face ID → Enrolled**, then trigger **Matching Face** when prompted.
- **Local Login Fallback**: If biometrics are unavailable or you tap **Use Username & Password**, sign in with:
  - **Username:** `alex@apple.com`
  - **Password:** `Password123!`

---

## Running Tests

Run the unit test suite (`SubscriptionTrackerTests`) from Xcode (**Cmd + U**) or via the terminal:

```bash
xcodebuild test \
  -project SubscriptionTracker.xcodeproj \
  -scheme SubscriptionTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

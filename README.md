# Commentary Box (iOS)

**Commentary Box** is a SwiftUI iOS cricket companion app featuring real-time live match scores, tournament schedules and points tables, ICC team rankings, player/team stats, cricket trivia mini-challenges, iOS Live Activities (Lock Screen & Dynamic Island), and Home/Lock Screen widgets.

---

## Features

### Core App (`commentarybox_ios`)
- **Authentication**: Sign in with Apple (`AuthenticationServices`) backed by Supabase Auth.
- **Home Feed (`HomeView`)**:
  - Real-time live match cards with live score updates via Supabase.
  - Horizontal carousel of upcoming matches.
  - Quick toggle for **Live Activities** (premium feature).
  - Navigation tiles for **Insights**, **Mini Challenges**, and **Teams**.
- **Match Details (`MatchDetailsView`)**:
  - Detailed match header, team-by-team batting (`BatsmanTableView`) and bowling (`BowlerTableView`) scorecards, and match info.
- **Tournaments (`TournamentView`)**:
  - Segmented views for **Previous** matches, **Upcoming** matches, and **Points Table** (`LeagueStanding` grouped by tournament stage).
- **Rankings (`PositionView`)**:
  - ICC Team Rankings across **TEST**, **ODI**, and **T20I** formats (`TeamRankingListView`).
- **Teams & Players (`TeamsSelectionView`, `TeamListView`, `TeamDetailView`, `PlayerListView`, `PlayerDetailFullView`)**:
  - Browse **National** and **IPL** teams, squad rosters, and individual player career statistics.
  - **Player Comparison (`ComparisonView`)**: Side-by-side batting and bowling career stat comparison between two players.
- **Insights & Mini Challenges (`InsightsView`, `MiniChallengesView`)**:
  - **Rules** (`RulesView`), **Fast Facts** (`FactsView`), and **Venues** (`VenuesView`).
  - **Mini Challenges**: Category-based cricket quizzes (`ChallengeCategoryView`, `QuestionCardView`) with a global **Top Challengers** leaderboard.
- **Profile (`ProfileView`)**:
  - Editable display name, Quiz Master score progress, Live Activity league preferences, and account management.

### Widgets & Live Activities (`Commentary Box` Extension)
Bundled in `Commentary_BoxBundle`:
- **Live Activity (`Commentary_BoxLiveActivity`)**:
  - Lock Screen / StandBy banner and **Dynamic Island** (expanded, compact, and minimal views) showing live team flags, scores, current innings, and chase targets (`Need X in Y`).
  - Supports **Push-to-Start** and activity push tokens synced to Supabase (`live_activity_tokens` table) via `LiveActivityManager`.
- **Match Countdown Widget (`CountdownWidget`)**: Small Home Screen widget counting down to the next upcoming match.
- **Upcoming Matches Widget (`UpcomingMatchesWidget`)**: Supports `systemSmall`, `systemLarge`, `accessoryInline`, and `accessoryRectangular` families.
- **Previous Matches Widget (`PreviousMatchesWidget`)**: Displays results from the last 3 matches (`systemSmall` and `systemLarge`).
- **ICC Ranking Widget (`ICCRankingWidget`)**: Configurable via `ICCRankingIntent` (`AppIntents`) to display top team or player rankings.
- **Control Center Widget (`Commentary_BoxControl`)**: Control widget (`ControlWidget`) template.

### Monetization & Ads
- **Subscriptions (`SubscriptionManager`)**: Powered by **RevenueCat** (`RevenueCat` & `RevenueCatUI`) with a `"premium"` entitlement and local StoreKit testing configuration (`Commentary Box.storekit` — Monthly and 3-Month plans with 3-day free trial).
- **Ads (`AdBannerView`, `InterstitialAdLoader`)**: **Google Mobile Ads** banners and cooldown-gated interstitials shown only to non-premium users, with App Tracking Transparency (`ATTConsent`).

---

## Tech Stack & Dependencies

- **Platform**: iOS 18.0+ (with iOS 26.0+ adaptive `TabView` minimize behavior)
- **Language**: Swift 5 / SwiftUI
- **Apple Frameworks**: `WidgetKit`, `ActivityKit`, `AppIntents`, `AuthenticationServices`, `StoreKit`, `Combine`
- **Swift Package Manager Dependencies**:
  - [supabase-swift](https://github.com/supabase/supabase-swift) (`Supabase`, `Auth`, `PostgREST`, `Storage`)
  - [purchases-ios-spm](https://github.com/RevenueCat/purchases-ios-spm.git) (`RevenueCat`, `RevenueCatUI`)
  - [swift-package-manager-google-mobile-ads](https://github.com/googleads/swift-package-manager-google-mobile-ads.git) (`GoogleMobileAds`)

---

## Project Structure

```text
commentarybox_ios/
├── commentarybox_ios.xcodeproj/          # Xcode project & SPM configuration
├── Commentary Box.storekit               # StoreKit local testing configuration
├── commentarybox-ios-Info.plist          # Main app Info.plist (AdMob ID & SKAdNetworkItems)
├── commentarybox_ios/                    # Main iOS app target
│   ├── commentarybox_iosApp.swift        # App entry point (RevenueCat, LiveActivity, Ads, ATT)
│   ├── ContentView.swift                 # Root TabView, review & paywall cadence
│   ├── SupabaseManager.swift             # Supabase client, auth, profile & data queries
│   ├── SubscriptionManager.swift         # RevenueCat entitlement state & Supabase sync
│   ├── LiveActivityManager.swift         # ActivityKit push-to-start & token management
│   ├── Theme.swift                       # Colors, custom fonts (Sansation, RacingSansOne)
│   ├── Ads/                              # AdMob Banner, Interstitial & ATT consent
│   ├── DataModels/                       # Codable models (Matches, Teams, Players, Rankings, etc.)
│   ├── ViewModels/                       # Home, MatchDetails, Insights, Comparison, Ranking VMs
│   ├── Views/                            # SwiftUI views organized by feature
│   ├── Extensions/                       # String, Date, View, UIScreen helpers
│   └── Utilities/                        # AppError handling
└── Commentary Box/                       # Widget & Live Activity Extension target
    ├── Commentary_BoxBundle.swift        # WidgetBundle entry point
    ├── Commentary_BoxLiveActivity.swift  # Lock Screen & Dynamic Island Live Activity UI
    ├── Commentary_BoxControl.swift       # ControlWidget implementation
    ├── MatchLiveActivityAttributes.swift # Shared ActivityAttributes & ContentState
    ├── SupabaseWidgetManager.swift       # Lightweight Supabase fetcher for widgets
    └── Widgets/
        ├── Countdown/                    # CountdownWidget
        ├── UpcomingMatches/              # UpcomingMatchesWidget
        ├── PreviousMatches/              # PreviousMatchesWidget
        ├── ICCRanking/                   # ICCRankingWidget + AppIntent
        └── Shared/                       # Shared widget styles
```

---

## Setup & Configuration

1. **Open in Xcode**:
   Open `commentarybox_ios.xcodeproj` in Xcode (Swift Package Manager will resolve `Supabase`, `RevenueCat`, and `GoogleMobileAds` automatically).
2. **Capabilities & Entitlements**:
   Both the main app (`commentarybox_ios.entitlements`) and widget extension (`Commentary Box.entitlements`) are configured with:
   - **App Groups**: `group.atharv.choughule.dev.commentarybox-liveactivity`
   - **Push Notifications** (`aps-environment`) for remote Live Activity updates
   - **Sign in with Apple** (`com.apple.developer.applesignin`) on the main app target
3. **Backend & Keys**:
   - **Supabase**: Configured in `SupabaseManager.swift` and `SupabaseWidgetManager.swift`.
   - **RevenueCat**: Configured in `commentarybox_iosApp.swift` (`Purchases.configure(withAPIKey:)`).
   - **Google Mobile Ads**: `GADApplicationIdentifier` is set in `commentarybox-ios-Info.plist`, with debug test ad unit IDs enabled under `#if DEBUG`.
4. **StoreKit Testing**:
   Select `Commentary Box.storekit` in the Xcode scheme's **Run > Options > StoreKit Configuration** to test subscriptions locally.
